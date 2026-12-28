import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';

const CLIENT_ID = Deno.env.get('ZOHO_CLIENT_ID')!;
const CLIENT_SECRET = Deno.env.get('ZOHO_CLIENT_SECRET')!;
const REFRESH_TOKEN = Deno.env.get('ZOHO_REFRESH_TOKEN')!;
const ACCOUNTS_BASE = Deno.env.get('ZOHO_ACCOUNTS_BASE') ?? 'https://accounts.zoho.in';
const SHEET_BASE = Deno.env.get('ZOHO_SHEET_BASE') ?? 'https://sheet.zoho.in';
const WORKBOOK_ID = Deno.env.get('ZOHO_WORKBOOK_ID') ?? 'rsrnx2f3260e3658d4456b4b83a5660ee70db';
const WORKSHEET_NAME = Deno.env.get('ZOHO_WORKSHEET_NAME') ?? 'Sheet1';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

let cachedToken: { value: string; expiresAt: number } | null = null;
let cachedWorksheet = WORKSHEET_NAME || '';

async function getAccessToken(): Promise<string> {
  if (cachedToken && Date.now() < cachedToken.expiresAt) return cachedToken.value;
  const params = new URLSearchParams({
    refresh_token: REFRESH_TOKEN,
    client_id: CLIENT_ID,
    client_secret: CLIENT_SECRET,
    grant_type: 'refresh_token',
  });
  const res = await fetch(`${ACCOUNTS_BASE}/oauth/v2/token?${params}`, { method: 'POST' });
  const data = await res.json();
  if (!data.access_token) throw new Error(data.error ?? 'Failed to get Zoho access token');
  cachedToken = {
    value: data.access_token,
    expiresAt: Date.now() + ((data.expires_in ?? 3600) - 60) * 1000,
  };
  return cachedToken.value;
}

async function resolveWorksheet(token: string): Promise<string> {
  if (cachedWorksheet) return cachedWorksheet;
  const res = await fetch(`${SHEET_BASE}/api/v2/${WORKBOOK_ID}`, {
    method: 'POST',
    headers: {
      Authorization: `Zoho-oauthtoken ${token}`,
      'Content-Type': 'application/x-www-form-urlencoded',
    },
    body: 'method=worksheet.list',
  });
  const data = await res.json();
  const ws = data.worksheet_names?.[0];
  if (!ws?.worksheet_name) throw new Error('No worksheet found in workbook');
  cachedWorksheet = ws.worksheet_name;
  return cachedWorksheet;
}

serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ status: 'failure', message: 'Method not allowed' }), {
      status: 405,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }

  try {
    const row = await req.json();
    const token = await getAccessToken();
    const worksheet = await resolveWorksheet(token);

    const body = new URLSearchParams({
      method: 'worksheet.jsondata.append',
      worksheet_name: worksheet,
      header_row: '1',
      json_data: JSON.stringify([row]),
    });

    const res = await fetch(`${SHEET_BASE}/api/v2/${WORKBOOK_ID}`, {
      method: 'POST',
      headers: {
        Authorization: `Zoho-oauthtoken ${token}`,
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: body.toString(),
    });
    const data = await res.json();

    if (data.status !== 'success') {
      return new Response(JSON.stringify({ status: 'failure', message: data.message ?? 'Zoho rejected the submission' }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    return new Response(JSON.stringify({ status: 'success' }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (err) {
    return new Response(JSON.stringify({ status: 'failure', message: String(err) }), {
      status: 200,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
