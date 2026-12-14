// Supabase Client Configuration
// Replace these with your actual Supabase project credentials
const SUPABASE_URL = 'YOUR_SUPABASE_URL';
const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_KEY';

// Initialize Supabase client
let supabase;

try {
  supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
} catch (error) {
  console.error('Failed to initialize Supabase client:', error);
}

// ==================== AUTHENTICATION ====================

/**
 * Sign in with email and password
 */
async function signIn(email, password) {
  try {
    const { data, error } = await supabase.auth.signInWithPassword({
      email: email,
      password: password,
    });

    if (error) throw error;

    // Fetch user's institution data
    const { data: userData, error: userError } = await supabase
      .from('users')
      .select(`
        *,
        institutions (*)
      `)
      .eq('email', email)
      .single();

    if (userError) throw userError;

    // Store user info in localStorage
    localStorage.setItem('userEmail', email);
    localStorage.setItem('userId', userData.id);
    localStorage.setItem('userName', userData.full_name);
    localStorage.setItem('userInstitution', userData.institutions.name);
    localStorage.setItem('institutionId', userData.institution_id);
    localStorage.setItem('userRole', userData.role);

    return { success: true, data: userData };
  } catch (error) {
    console.error('Sign in error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Sign out
 */
async function signOut() {
  try {
    const { error } = await supabase.auth.signOut();
    if (error) throw error;

    // Clear localStorage
    localStorage.clear();
    return { success: true };
  } catch (error) {
    console.error('Sign out error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Sign up new user
 */
async function signUp(email, password, fullName, institutionName, country) {
  try {
    // First create auth user
    const { data: authData, error: authError } = await supabase.auth.signUp({
      email: email,
      password: password,
    });

    if (authError) throw authError;

    // Create institution
    const { data: institutionData, error: institutionError } = await supabase
      .from('institutions')
      .insert({
        name: institutionName,
        country: country,
        email: email,
      })
      .select()
      .single();

    if (institutionError) throw institutionError;

    // Create user record
    const { data: userData, error: userError } = await supabase
      .from('users')
      .insert({
        institution_id: institutionData.id,
        email: email,
        full_name: fullName,
        role: 'admin',
      })
      .select()
      .single();

    if (userError) throw userError;

    return { success: true, data: userData };
  } catch (error) {
    console.error('Sign up error:', error);
    return { success: false, error: error.message };
  }
}

// ==================== DATA SUBMISSIONS ====================

/**
 * Submit institutional data
 */
async function submitData(submissionData) {
  try {
    const institutionId = localStorage.getItem('institutionId');
    const userId = localStorage.getItem('userId');

    const { data, error } = await supabase
      .from('data_submissions')
      .insert({
        institution_id: institutionId,
        submitted_by: userId,
        ...submissionData,
      })
      .select()
      .single();

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Data submission error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get all submissions for current institution
 */
async function getSubmissions() {
  try {
    const institutionId = localStorage.getItem('institutionId');

    const { data, error } = await supabase
      .from('data_submissions')
      .select('*')
      .eq('institution_id', institutionId)
      .order('submitted_at', { ascending: false });

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Get submissions error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Update submission
 */
async function updateSubmission(submissionId, updateData) {
  try {
    const { data, error } = await supabase
      .from('data_submissions')
      .update(updateData)
      .eq('id', submissionId)
      .select()
      .single();

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Update submission error:', error);
    return { success: false, error: error.message };
  }
}

// ==================== CONTACTS ====================

/**
 * Add new contact
 */
async function addContact(contactData) {
  try {
    const institutionId = localStorage.getItem('institutionId');

    const { data, error } = await supabase
      .from('contacts')
      .insert({
        institution_id: institutionId,
        ...contactData,
      })
      .select()
      .single();

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Add contact error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get all contacts for current institution
 */
async function getContacts() {
  try {
    const institutionId = localStorage.getItem('institutionId');

    const { data, error } = await supabase
      .from('contacts')
      .select('*')
      .eq('institution_id', institutionId)
      .order('created_at', { ascending: false });

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Get contacts error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Update contact
 */
async function updateContact(contactId, updateData) {
  try {
    const { data, error } = await supabase
      .from('contacts')
      .update(updateData)
      .eq('id', contactId)
      .select()
      .single();

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Update contact error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Delete contact
 */
async function deleteContact(contactId) {
  try {
    const { error } = await supabase
      .from('contacts')
      .delete()
      .eq('id', contactId);

    if (error) throw error;

    return { success: true };
  } catch (error) {
    console.error('Delete contact error:', error);
    return { success: false, error: error.message };
  }
}

// ==================== SETTINGS ====================

/**
 * Get institution settings
 */
async function getSettings() {
  try {
    const institutionId = localStorage.getItem('institutionId');

    const { data, error } = await supabase
      .from('institution_settings')
      .select('*')
      .eq('institution_id', institutionId)
      .single();

    if (error && error.code !== 'PGRST116') throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Get settings error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Update institution settings
 */
async function updateSettings(settingsData) {
  try {
    const institutionId = localStorage.getItem('institutionId');

    const { data, error } = await supabase
      .from('institution_settings')
      .upsert({
        institution_id: institutionId,
        ...settingsData,
      })
      .select()
      .single();

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Update settings error:', error);
    return { success: false, error: error.message };
  }
}

// ==================== STATISTICS ====================

/**
 * Get statistics for dashboard
 */
async function getStatistics() {
  try {
    const institutionId = localStorage.getItem('institutionId');

    // Get submission count
    const { count: totalSubmissions, error: countError } = await supabase
      .from('data_submissions')
      .select('*', { count: 'exact', head: true })
      .eq('institution_id', institutionId);

    if (countError) throw countError;

    // Get pending submissions
    const { count: pendingSubmissions, error: pendingError } = await supabase
      .from('data_submissions')
      .select('*', { count: 'exact', head: true })
      .eq('institution_id', institutionId)
      .eq('status', 'pending');

    if (pendingError) throw pendingError;

    // Get latest submission data
    const { data: latestSubmission, error: latestError } = await supabase
      .from('data_submissions')
      .select('*')
      .eq('institution_id', institutionId)
      .order('submitted_at', { ascending: false })
      .limit(1)
      .single();

    if (latestError && latestError.code !== 'PGRST116') throw latestError;

    return {
      success: true,
      data: {
        totalSubmissions: totalSubmissions || 0,
        pendingSubmissions: pendingSubmissions || 0,
        latestSubmission: latestSubmission || null,
      },
    };
  } catch (error) {
    console.error('Get statistics error:', error);
    return { success: false, error: error.message };
  }
}

// ==================== EXPORT ====================

// Export functions for use in other files
if (typeof module !== 'undefined' && module.exports) {
  module.exports = {
    signIn,
    signOut,
    signUp,
    submitData,
    getSubmissions,
    updateSubmission,
    addContact,
    getContacts,
    updateContact,
    deleteContact,
    getSettings,
    updateSettings,
    getStatistics,
  };
}
