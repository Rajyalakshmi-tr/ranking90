import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const SUPABASE_URL = Deno.env.get('SUPABASE_URL')!;
const SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const ADMIN_SECRET = Deno.env.get('admin_key')!;

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type, x-admin-key',
};

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

function generatePassword(): string {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghjkmnpqrstuvwxyz23456789!@#';
  const bytes = new Uint8Array(16);
  crypto.getRandomValues(bytes);
  return Array.from(bytes, (b) => chars[b % chars.length]).join('');
}

async function rest(path: string, init?: RequestInit) {
  const res = await fetch(`${SUPABASE_URL}/rest/v1/${path}`, {
    ...init,
    headers: {
      Authorization: `Bearer ${SERVICE_ROLE_KEY}`,
      apikey: SERVICE_ROLE_KEY,
      'Content-Type': 'application/json',
      Prefer: 'return=minimal',
      ...(init?.headers ?? {}),
    },
  });
  if (!res.ok) throw new Error(`DB error: ${res.status} ${await res.text()}`);
  const text = await res.text();
  return text ? JSON.parse(text) : null;
}

serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });
  if (req.method !== 'POST') return json({ status: 'failure', message: 'Method not allowed' }, 405);

  if (!ADMIN_SECRET || req.headers.get('x-admin-key') !== ADMIN_SECRET) {
    return json({ status: 'failure', message: 'Unauthorized' }, 401);
  }

  try {
    const { action, email, name, password } = await req.json();

    if (action === 'list') {
      const rows = await rest('access_requests?select=*&order=created_at.desc');
      return json({ status: 'success', requests: rows });
    }

    if (!email) return json({ status: 'failure', message: 'email is required' });

    if (action === 'reject') {
      await rest(`access_requests?email=eq.${encodeURIComponent(email)}`, {
        method: 'PATCH',
        body: JSON.stringify({
          status: 'rejected',
          reviewed_at: new Date().toISOString(),
          reviewed_by: 'admin',
        }),
      });
      return json({ status: 'success' });
    }

    if (action === 'approve') {
      const tempPassword = password || generatePassword();

      const createRes = await fetch(`${SUPABASE_URL}/auth/v1/admin/users`, {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${SERVICE_ROLE_KEY}`,
          apikey: SERVICE_ROLE_KEY,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          email,
          password: tempPassword,
          email_confirm: true,
          user_metadata: name ? { name } : {},
        }),
      });
      const createData = await createRes.json();

      if (!createRes.ok) {
        return json({
          status: 'failure',
          message: createData.msg || createData.message || 'Could not create user',
        });
      }

      await rest(`access_requests?email=eq.${encodeURIComponent(email)}`, {
        method: 'PATCH',
        body: JSON.stringify({
          status: 'approved',
          reviewed_at: new Date().toISOString(),
          reviewed_by: 'admin',
        }),
      });

      return json({ status: 'success', email, temp_password: tempPassword });
    }

    return json({ status: 'failure', message: 'Unknown action' });
  } catch (err) {
    return json({ status: 'failure', message: String(err) });
  }
});
