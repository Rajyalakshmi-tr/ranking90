# TR Rankings - Supabase Integration Setup Guide

This guide will help you set up Supabase for the TR Rankings Institutional Dashboard.

## Prerequisites

- A Supabase account (free tier available at https://supabase.com)
- Basic knowledge of SQL (optional, as we provide the schema)

## Step 1: Create Supabase Project

1. Go to [https://supabase.com](https://supabase.com)
2. Sign up or log in
3. Click "New Project"
4. Fill in the project details:
   - **Name**: TR Rankings Dashboard
   - **Database Password**: Choose a strong password (save it!)
   - **Region**: Choose the region closest to your users
5. Click "Create new project"
6. Wait for the project to be provisioned (this may take 1-2 minutes)

## Step 2: Get Your Credentials

1. Once your project is ready, go to **Settings > API**
2. Copy the following values:
   - **Project URL** (looks like: `https://xxxxxxxx.supabase.co`)
   - **anon public** key (looks like: `eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...`)

## Step 3: Configure the Database Schema

1. Go to the **SQL Editor** in your Supabase dashboard
2. Click "New Query"
3. Copy the entire contents of `supabase-setup.sql`
4. Paste it into the SQL Editor
5. Click "Run" to execute the schema
6. Verify that all tables were created successfully

## Step 4: Update Supabase Client Configuration

1. Open `supabase-client.js`
2. Replace the placeholder values with your actual credentials:

```javascript
const SUPABASE_URL = 'https://your-project-id.supabase.co';
const SUPABASE_ANON_KEY = 'your-anon-key-here';
```

3. Save the file

## Step 5: Enable Email Authentication

1. Go to **Authentication > Providers** in your Supabase dashboard
2. Click on **Email**
3. Enable "Confirm email" (optional but recommended)
4. Enable "Enable email provider"
5. Click "Save"

## Step 6: Update Portal Login

1. Open `portal.html`
2. Replace the login form script with the Supabase authentication:

```javascript
document.getElementById('loginForm').addEventListener('submit', async function(e) {
  e.preventDefault();
  const email = document.getElementById('email').value;
  const password = document.getElementById('password').value;

  const result = await signIn(email, password);

  if (result.success) {
    window.location.href = 'dashboard.html';
  } else {
    alert('Login failed: ' + result.error);
  }
});
```

3. Add the Supabase client script to portal.html (before the closing </body> tag):

```html
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script src="supabase-client.js"></script>
```

## Step 7: Update Dashboard with Real Data

1. Open `dashboard.html`
2. Add the Supabase client scripts:

```html
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script src="supabase-client.js"></script>
```

3. Replace the mock data loading with real Supabase calls. For example, to load statistics:

```javascript
async function loadDashboardData() {
  const stats = await getStatistics();
  if (stats.success) {
    // Update UI with real statistics
    document.querySelector('.stat-card:nth-child(1) .stat-card-value').textContent = stats.data.totalSubmissions;
    document.querySelector('.stat-card:nth-child(2) .stat-card-value').textContent = stats.data.pendingSubmissions;
  }
}

loadDashboardData();
```

## Step 8: Test the Integration

1. Open `portal.html` in your browser
2. Try to sign up a new user (you'll need to add a registration form)
3. Or sign in with the demo user created in the SQL:
   - Email: `admin@trranking.com`
   - Password: You'll need to set this via Supabase Auth > Users

4. Verify that you can access the dashboard
5. Test data submission
6. Test contact management
7. Test settings

## Database Schema Overview

### Tables Created:

1. **institutions** - Stores institution information
2. **users** - Stores user accounts linked to institutions
3. **data_submissions** - Stores all data submissions
4. **contacts** - Stores contact persons for each institution
5. **institution_settings** - Stores institution preferences

### Security Features:

- **Row Level Security (RLS)**: Users can only access their own institution's data
- **Role-based access**: Admin, Editor, Viewer roles
- **UUID primary keys**: Secure, unique identifiers
- **Timestamps**: Automatic created_at and updated_at tracking

## Next Steps

### Optional Enhancements:

1. **Add Registration Form**: Create a registration page for new institutions
2. **Add Password Reset**: Implement forgot password functionality
3. **Add Email Verification**: Require email verification before login
4. **Add Data Validation**: Implement client-side and server-side validation
5. **Add File Upload**: Allow institutions to upload supporting documents
6. **Add Export to CSV**: Implement CSV export for submissions
7. **Add Charts**: Integrate Chart.js or similar for statistics visualization

### Deployment:

1. **Deploy to Netlify/Vercel**: These platforms support static sites with serverless functions
2. **Environment Variables**: Store Supabase credentials in environment variables
3. **Custom Domain**: Set up a custom domain for your portal
4. **SSL/HTTPS**: Ensure your site is served over HTTPS

## Troubleshooting

### Common Issues:

1. **"Failed to initialize Supabase client"**
   - Check that you've replaced the placeholder credentials
   - Verify your Supabase project is active

2. **"Permission denied" errors**
   - Check that RLS policies are correctly applied
   - Verify user is authenticated
   - Check user's role permissions

3. **Login not working**
   - Verify email authentication is enabled
   - Check if email confirmation is required
   - Try resetting the user's password in Supabase dashboard

4. **Data not saving**
   - Check browser console for errors
   - Verify RLS policies allow inserts
   - Check that all required fields are provided

## Support

For issues or questions:
- Email: admin@trranking.com
- Supabase Documentation: https://supabase.com/docs
- Supabase Discord: https://supabase.com/discord

## Security Best Practices

1. **Never commit credentials** to version control
2. **Use environment variables** for sensitive data
3. **Enable email verification** for new users
4. **Implement rate limiting** on authentication endpoints
5. **Regularly review RLS policies**
6. **Keep dependencies updated**
7. **Monitor database access logs**
