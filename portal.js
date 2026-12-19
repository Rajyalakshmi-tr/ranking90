(() => {
  // ============================================
  // SUPABASE CLIENT INITIALIZATION
  // ============================================
  const SUPABASE_URL = 'https://jeaxzurnvuyzuernqovj.supabase.co';
  const SUPABASE_ANON_KEY = 'sb_publishable_WfNTASFUCg9jXx4wXkJwug_lvU0Uh1U';
  
  let supabase = null;
  let currentUser = null;
  let userId = null;

  // Initialize Supabase if credentials are provided
  if (SUPABASE_URL !== 'https://your-project.supabase.co' && SUPABASE_ANON_KEY !== 'your-anon-key') {
    try {
      supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);
    } catch (error) {
      console.error('Supabase initialization failed:', error);
    }
  }

  // Get user ID - from session or fallback to guest/demo
  async function getUserId() {
    if (supabase) {
      try {
        const { data: { session } } = await supabase.auth.getSession();
        if (session?.user) {
          currentUser = session.user;
          userId = session.user.id;
          return userId;
        }
      } catch (error) {
        console.error('Error getting session:', error);
      }
    }
    
    // Fallback to guest/demo ID
    userId = 'guest-demo-user';
    return userId;
  }

  // ============================================
  // LOCAL STORAGE KEYS
  // ============================================
  const DRAFT_KEY_PREFIX = 'tr-ranking-draft-';
  const RANKING_ID = 'tr-wur-2028';

  function getDraftKey() {
    return `${DRAFT_KEY_PREFIX}${userId}-${RANKING_ID}`;
  }

  // ============================================
  // DOM ELEMENTS
  // ============================================
  const userEmailEl = document.getElementById('userEmail');
  const signOutBtn = document.getElementById('signOutBtn');
  const startSubmissionBtn = document.getElementById('startSubmissionBtn');
  const guidelinesBtn = document.getElementById('guidelinesBtn');
  const rankingCard = document.getElementById('rankingCard');
  const submissionForm = document.getElementById('submissionForm');
  const guidelinesModal = document.getElementById('guidelinesModal');
  const closeGuidelinesBtn = document.getElementById('closeGuidelinesBtn');
  const saveDraftBtn = document.getElementById('saveDraftBtn');
  const submitBtn = document.getElementById('submitBtn');
  const progressFill = document.getElementById('progressFill');
  const progressText = document.getElementById('progressText');
  const sidebarToggle = document.querySelector('.sidebar-toggle');
  const uploadDropzone = document.getElementById('uploadDropzone');
  const fileInput = document.getElementById('fileInput');
  const uploadList = document.getElementById('uploadList');

  // ============================================
  // INITIALIZATION
  // ============================================
  async function init() {
    userId = await getUserId();
    
    // Update user email display
    if (currentUser?.email) {
      userEmailEl.textContent = currentUser.email;
    } else {
      userEmailEl.textContent = 'guest@demo.local';
    }

    // Load saved draft
    loadDraft();

    // Setup event listeners
    setupEventListeners();
  }

  // ============================================
  // EVENT LISTENERS
  // ============================================
  function setupEventListeners() {
    // Tab switching
    document.querySelectorAll('.tab-btn').forEach(btn => {
      btn.addEventListener('click', () => switchTab(btn.dataset.tab));
    });

    // Sidebar navigation
    document.querySelectorAll('.sidebar-link:not(.disabled)').forEach(link => {
      link.addEventListener('click', (e) => {
        e.preventDefault();
        handleNavigation(link.dataset.section);
      });
    });

    // Sidebar toggle
    if (sidebarToggle) {
      sidebarToggle.addEventListener('click', () => {
        const isExpanded = sidebarToggle.getAttribute('aria-expanded') === 'true';
        sidebarToggle.setAttribute('aria-expanded', !isExpanded);
        const submenu = document.getElementById('statistics-menu');
        if (submenu) {
          submenu.style.display = isExpanded ? 'none' : 'block';
        }
      });
    }

    // Start submission
    if (startSubmissionBtn) {
      startSubmissionBtn.addEventListener('click', startSubmission);
    }

    // Guidelines modal
    if (guidelinesBtn) {
      guidelinesBtn.addEventListener('click', () => {
        guidelinesModal.style.display = 'flex';
      });
    }

    if (closeGuidelinesBtn) {
      closeGuidelinesBtn.addEventListener('click', () => {
        guidelinesModal.style.display = 'none';
      });
    }

    // Close modal on backdrop click
    if (guidelinesModal) {
      guidelinesModal.addEventListener('click', (e) => {
        if (e.target === guidelinesModal) {
          guidelinesModal.style.display = 'none';
        }
      });
    }

    // Save draft
    if (saveDraftBtn) {
      saveDraftBtn.addEventListener('click', saveDraft);
    }

    // Submit
    if (submitBtn) {
      submitBtn.addEventListener('click', handleSubmit);
    }

    // Sign out
    if (signOutBtn) {
      signOutBtn.addEventListener('click', handleSignOut);
    }

    // Auto-save on input change
    document.querySelectorAll('.form-group input').forEach(input => {
      input.addEventListener('input', debounce(updateProgress, 300));
    });

    // File upload
    if (uploadDropzone && fileInput) {
      uploadDropzone.addEventListener('click', () => fileInput.click());
      uploadDropzone.addEventListener('dragover', (e) => {
        e.preventDefault();
        uploadDropzone.style.borderColor = 'var(--navy)';
        uploadDropzone.style.background = 'var(--pale)';
      });
      uploadDropzone.addEventListener('dragleave', () => {
        uploadDropzone.style.borderColor = 'var(--line)';
        uploadDropzone.style.background = 'white';
      });
      uploadDropzone.addEventListener('drop', handleFileDrop);
      fileInput.addEventListener('change', handleFileSelect);
    }
  }

  // ============================================
  // TAB SWITCHING
  // ============================================
  function switchTab(tabId) {
    // Update buttons
    document.querySelectorAll('.tab-btn').forEach(btn => {
      btn.classList.toggle('active', btn.dataset.tab === tabId);
    });

    // Update panels
    document.querySelectorAll('.tab-panel').forEach(panel => {
      panel.classList.toggle('active', panel.id === `panel-${tabId}`);
    });
  }

  // ============================================
  // NAVIGATION
  // ============================================
  function handleNavigation(section) {
    // Update active state
    document.querySelectorAll('.sidebar-link').forEach(link => {
      link.classList.toggle('active', link.dataset.section === section);
    });

    // For demo, just show alerts for other sections
    if (section !== 'data-submission') {
      alert(`${section.charAt(0).toUpperCase() + section.slice(1)} section is not yet implemented.`);
    }
  }

  // ============================================
  // START SUBMISSION
  // ============================================
  function startSubmission() {
    rankingCard.style.display = 'none';
    submissionForm.style.display = 'block';
  }

  // ============================================
  // DRAFT MANAGEMENT
  // ============================================
  function saveDraft() {
    const formData = collectFormData();
    const draftKey = getDraftKey();
    
    localStorage.setItem(draftKey, JSON.stringify(formData));
    
    // Show save confirmation
    const originalText = saveDraftBtn.textContent;
    saveDraftBtn.textContent = 'Saved!';
    saveDraftBtn.disabled = true;
    
    setTimeout(() => {
      saveDraftBtn.textContent = originalText;
      saveDraftBtn.disabled = false;
    }, 2000);
  }

  function loadDraft() {
    const draftKey = getDraftKey();
    const savedDraft = localStorage.getItem(draftKey);
    
    if (savedDraft) {
      try {
        const formData = JSON.parse(savedDraft);
        populateFormData(formData);
        updateProgress();
      } catch (error) {
        console.error('Error loading draft:', error);
      }
    }
  }

  function collectFormData() {
    const formData = {
      facultyStudents: {
        totalFaculty: document.getElementById('totalFaculty')?.value || '',
        totalStudents: document.getElementById('totalStudents')?.value || '',
        facultyStudentRatio: document.getElementById('facultyStudentRatio')?.value || '',
        phdFaculty: document.getElementById('phdFaculty')?.value || ''
      },
      researchCitations: {
        researchPapers: document.getElementById('researchPapers')?.value || '',
        citationsPerPaper: document.getElementById('citationsPerPaper')?.value || '',
        hIndex: document.getElementById('hIndex')?.value || '',
        researchIncome: document.getElementById('researchIncome')?.value || ''
      },
      internationalization: {
        internationalFaculty: document.getElementById('internationalFaculty')?.value || '',
        internationalStudents: document.getElementById('internationalStudents')?.value || '',
        exchangePrograms: document.getElementById('exchangePrograms')?.value || '',
        internationalPartnerships: document.getElementById('internationalPartnerships')?.value || ''
      },
      uploadedFiles: []
    };

    // Collect uploaded file names
    document.querySelectorAll('.upload-item-name').forEach(item => {
      formData.uploadedFiles.push(item.textContent);
    });

    return formData;
  }

  function populateFormData(formData) {
    if (formData.facultyStudents) {
      if (document.getElementById('totalFaculty')) document.getElementById('totalFaculty').value = formData.facultyStudents.totalFaculty || '';
      if (document.getElementById('totalStudents')) document.getElementById('totalStudents').value = formData.facultyStudents.totalStudents || '';
      if (document.getElementById('facultyStudentRatio')) document.getElementById('facultyStudentRatio').value = formData.facultyStudents.facultyStudentRatio || '';
      if (document.getElementById('phdFaculty')) document.getElementById('phdFaculty').value = formData.facultyStudents.phdFaculty || '';
    }

    if (formData.researchCitations) {
      if (document.getElementById('researchPapers')) document.getElementById('researchPapers').value = formData.researchCitations.researchPapers || '';
      if (document.getElementById('citationsPerPaper')) document.getElementById('citationsPerPaper').value = formData.researchCitations.citationsPerPaper || '';
      if (document.getElementById('hIndex')) document.getElementById('hIndex').value = formData.researchCitations.hIndex || '';
      if (document.getElementById('researchIncome')) document.getElementById('researchIncome').value = formData.researchCitations.researchIncome || '';
    }

    if (formData.internationalization) {
      if (document.getElementById('internationalFaculty')) document.getElementById('internationalFaculty').value = formData.internationalization.internationalFaculty || '';
      if (document.getElementById('internationalStudents')) document.getElementById('internationalStudents').value = formData.internationalization.internationalStudents || '';
      if (document.getElementById('exchangePrograms')) document.getElementById('exchangePrograms').value = formData.internationalization.exchangePrograms || '';
      if (document.getElementById('internationalPartnerships')) document.getElementById('internationalPartnerships').value = formData.internationalization.internationalPartnerships || '';
    }
  }

  // ============================================
  // PROGRESS TRACKING
  // ============================================
  function updateProgress() {
    const inputs = document.querySelectorAll('.form-group input');
    let filled = 0;
    let total = inputs.length;

    inputs.forEach(input => {
      if (input.value.trim() !== '') filled++;
    });

    const percentage = Math.round((filled / total) * 100);
    
    if (progressFill) {
      progressFill.style.width = `${percentage}%`;
    }
    if (progressText) {
      progressText.textContent = `${percentage}% Complete`;
    }
  }

  // ============================================
  // FILE UPLOAD
  // ============================================
  function handleFileDrop(e) {
    e.preventDefault();
    uploadDropzone.style.borderColor = 'var(--line)';
    uploadDropzone.style.background = 'white';
    
    const files = e.dataTransfer.files;
    handleFiles(files);
  }

  function handleFileSelect(e) {
    const files = e.target.files;
    handleFiles(files);
  }

  function handleFiles(files) {
    Array.from(files).forEach(file => {
      addFileToList(file);
    });
  }

  function addFileToList(file) {
    const item = document.createElement('div');
    item.className = 'upload-item';
    item.innerHTML = `
      <span class="upload-item-name">${file.name}</span>
      <button class="upload-item-remove" type="button">Remove</button>
    `;
    
    item.querySelector('.upload-item-remove').addEventListener('click', () => {
      item.remove();
    });
    
    if (uploadList) {
      uploadList.appendChild(item);
    }
  }

  // ============================================
  // FORM SUBMISSION
  // ============================================
  async function handleSubmit() {
    const formData = collectFormData();
    
    // Validate required fields
    if (!validateForm(formData)) {
      alert('Please fill in all required fields before submitting.');
      return;
    }

    // Save draft first
    saveDraft();

    // TODO: Submit to Supabase via Edge Function
    // This is where you would make a POST request to your Edge Function
    // Example:
    /*
    try {
      const response = await fetch('https://your-project.supabase.co/functions/v1/submit-ranking-data', {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${currentUser?.access_token || ''}`,
          'Content-Type': 'application/json'
        },
        body: JSON.stringify({
          userId: userId,
          rankingId: RANKING_ID,
          data: formData
        })
      });
      
      if (!response.ok) throw new Error('Submission failed');
      
      alert('Data submitted successfully!');
      // Clear draft after successful submission
      localStorage.removeItem(getDraftKey());
    } catch (error) {
      console.error('Submission error:', error);
      alert('Error submitting data. Please try again.');
    }
    */

    // For demo purposes
    alert('Data saved locally. In production, this would submit to the Supabase Edge Function.');
    console.log('Submission data:', formData);
  }

  function validateForm(formData) {
    // Simple validation - check if at least some fields are filled
    const hasData = Object.values(formData.facultyStudents).some(v => v) ||
                   Object.values(formData.researchCitations).some(v => v) ||
                   Object.values(formData.internationalization).some(v => v);
    return hasData;
  }

  // ============================================
  // SIGN OUT
  // ============================================
  async function handleSignOut() {
    if (supabase) {
      await supabase.auth.signOut();
    }
    
    // Clear local storage
    localStorage.removeItem(getDraftKey());
    
    // Redirect to home
    window.location.href = 'index.html';
  }

  // ============================================
  // UTILITY FUNCTIONS
  // ============================================
  function debounce(func, wait) {
    let timeout;
    return function executedFunction(...args) {
      const later = () => {
        clearTimeout(timeout);
        func(...args);
      };
      clearTimeout(timeout);
      timeout = setTimeout(later, wait);
    };
  }

  // Initialize on DOM ready
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
