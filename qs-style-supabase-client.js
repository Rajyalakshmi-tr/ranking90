// QS-Style Data Submission Functions for TR Rankings
// These functions handle the comprehensive data submission system

// ==================== SUBMISSION CATEGORIES ====================

/**
 * Get all submission categories
 */
async function getSubmissionCategories() {
  try {
    const { data, error } = await supabase
      .from('submission_categories')
      .select('*')
      .eq('is_active', true)
      .order('display_order', { ascending: true });

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Get categories error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get category by code
 */
async function getCategoryByCode(code) {
  try {
    const { data, error } = await supabase
      .from('submission_categories')
      .select('*')
      .eq('code', code)
      .single();

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Get category error:', error);
    return { success: false, error: error.message };
  }
}

// ==================== SUBMISSION QUESTIONS ====================

/**
 * Get questions for a specific category
 */
async function getQuestionsByCategory(categoryId) {
  try {
    const { data, error } = await supabase
      .from('submission_questions')
      .select('*')
      .eq('category_id', categoryId)
      .order('display_order', { ascending: true });

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Get questions error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get questions by category code
 */
async function getQuestionsByCategoryCode(categoryCode) {
  try {
    const { data: category, error: categoryError } = await supabase
      .from('submission_categories')
      .select('id')
      .eq('code', categoryCode)
      .single();

    if (categoryError) throw categoryError;

    return await getQuestionsByCategory(category.id);
  } catch (error) {
    console.error('Get questions by code error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get question by code
 */
async function getQuestionByCode(questionCode) {
  try {
    const { data, error } = await supabase
      .from('submission_questions')
      .select('*')
      .eq('question_code', questionCode)
      .single();

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Get question error:', error);
    return { success: false, error: error.message };
  }
}

// ==================== INSTITUTIONAL DATA SUBMISSIONS ====================

/**
 * Create a new institutional data submission
 */
async function createInstitutionalSubmission(academicYear, submissionType = 'full') {
  try {
    const institutionId = localStorage.getItem('institutionId');
    const userId = localStorage.getItem('userId');

    const { data, error } = await supabase
      .from('institutional_data_submissions')
      .insert({
        institution_id: institutionId,
        academic_year: academicYear,
        submission_type: submissionType,
        submitted_by: userId,
        status: 'draft',
        completion_percentage: 0,
      })
      .select()
      .single();

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Create submission error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get all submissions for current institution
 */
async function getInstitutionalSubmissions() {
  try {
    const institutionId = localStorage.getItem('institutionId');

    const { data, error } = await supabase
      .from('institutional_data_submissions')
      .select('*')
      .eq('institution_id', institutionId)
      .order('academic_year', { ascending: false })
      .order('created_at', { ascending: false });

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Get submissions error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get submission by ID
 */
async function getSubmissionById(submissionId) {
  try {
    const { data, error } = await supabase
      .from('institutional_data_submissions')
      .select('*')
      .eq('id', submissionId)
      .single();

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Get submission error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Update submission status
 */
async function updateSubmissionStatus(submissionId, status, reviewNotes = null) {
  try {
    const userId = localStorage.getItem('userId');

    const updateData = {
      status: status,
    };

    if (status === 'submitted') {
      updateData.submitted_at = new Date().toISOString();
    }

    if (status === 'under_review' || status === 'approved' || status === 'rejected') {
      updateData.reviewed_by = userId;
      updateData.reviewed_at = new Date().toISOString();
    }

    if (reviewNotes) {
      updateData.review_notes = reviewNotes;
    }

    const { data, error } = await supabase
      .from('institutional_data_submissions')
      .update(updateData)
      .eq('id', submissionId)
      .select()
      .single();

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Update submission status error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Delete submission
 */
async function deleteSubmission(submissionId) {
  try {
    const { error } = await supabase
      .from('institutional_data_submissions')
      .delete()
      .eq('id', submissionId);

    if (error) throw error;

    return { success: true };
  } catch (error) {
    console.error('Delete submission error:', error);
    return { success: false, error: error.message };
  }
}

// ==================== SUBMISSION ANSWERS ====================

/**
 * Save answer for a question
 */
async function saveAnswer(submissionId, questionId, answerData) {
  try {
    const answerRecord = {
      submission_id: submissionId,
      question_id: questionId,
    };

    // Set the appropriate answer field based on data type
    if (answerData.value !== undefined && answerData.value !== null) {
      answerRecord.answer_value = String(answerData.value);
    }

    if (answerData.number !== undefined && answerData.number !== null) {
      answerRecord.answer_number = answerData.number;
    }

    if (answerData.date !== undefined && answerData.date !== null) {
      answerRecord.answer_date = answerData.date;
    }

    if (answerData.boolean !== undefined && answerData.boolean !== null) {
      answerRecord.answer_boolean = answerData.boolean;
    }

    if (answerData.notes) {
      answerRecord.notes = answerData.notes;
    }

    // Upsert the answer
    const { data, error } = await supabase
      .from('submission_answers')
      .upsert(answerRecord, {
        onConflict: 'submission_id,question_id',
      })
      .select()
      .single();

    if (error) throw error;

    // Recalculate completion percentage
    await recalculateCompletionPercentage(submissionId);

    return { success: true, data };
  } catch (error) {
    console.error('Save answer error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Save answer by question code
 */
async function saveAnswerByCode(submissionId, questionCode, answerData) {
  try {
    const { data: question, error: questionError } = await getQuestionByCode(questionCode);
    if (questionError) throw questionError;

    return await saveAnswer(submissionId, question.id, answerData);
  } catch (error) {
    console.error('Save answer by code error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get answers for a submission
 */
async function getSubmissionAnswers(submissionId) {
  try {
    const { data, error } = await supabase
      .from('submission_answers')
      .select(`
        *,
        submission_questions (*)
      `)
      .eq('submission_id', submissionId);

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Get answers error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get answers for a specific category
 */
async function getAnswersByCategory(submissionId, categoryId) {
  try {
    const { data, error } = await supabase
      .from('submission_answers')
      .select(`
        *,
        submission_questions (*)
      `)
      .eq('submission_id', submissionId)
      .in('question_id',
        supabase
          .from('submission_questions')
          .select('id')
          .eq('category_id', categoryId)
      );

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Get answers by category error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Delete answer
 */
async function deleteAnswer(submissionId, questionId) {
  try {
    const { error } = await supabase
      .from('submission_answers')
      .delete()
      .eq('submission_id', submissionId)
      .eq('question_id', questionId);

    if (error) throw error;

    // Recalculate completion percentage
    await recalculateCompletionPercentage(submissionId);

    return { success: true };
  } catch (error) {
    console.error('Delete answer error:', error);
    return { success: false, error: error.message };
  }
}

// ==================== PROGRESS TRACKING ====================

/**
 * Recalculate completion percentage for a submission
 */
async function recalculateCompletionPercentage(submissionId) {
  try {
    // Call the database function
    const { data, error } = await supabase.rpc('calculate_completion_percentage', {
      submission_id: submissionId,
    });

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Recalculate completion error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get submission progress by category
 */
async function getSubmissionProgress(submissionId) {
  try {
    const { data, error } = await supabase.rpc('get_submission_progress', {
      submission_id: submissionId,
    });

    if (error) throw error;

    return { success: true, data };
  } catch (error) {
    console.error('Get progress error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Get overall submission statistics
 */
async function getSubmissionStatistics(submissionId) {
  try {
    const { data: answers, error: answersError } = await getSubmissionAnswers(submissionId);
    if (answersError) throw answersError;

    const { data: categories, error: categoriesError } = await getSubmissionCategories();
    if (categoriesError) throw categoriesError;

    // Calculate statistics
    const totalQuestions = await supabase
      .from('submission_questions')
      .select('*', { count: 'exact', head: true });

    const answeredQuestions = answers.length;
    const completionPercentage = totalQuestions.count > 0
      ? Math.round((answeredQuestions / totalQuestions.count) * 100)
      : 0;

    return {
      success: true,
      data: {
        totalQuestions: totalQuestions.count,
        answeredQuestions,
        completionPercentage,
        categories: categories.length,
      },
    };
  } catch (error) {
    console.error('Get statistics error:', error);
    return { success: false, error: error.message };
  }
}

// ==================== BATCH OPERATIONS ====================

/**
 * Save multiple answers at once
 */
async function saveBatchAnswers(submissionId, answers) {
  try {
    const answerRecords = [];

    for (const answer of answers) {
      const { data: question, error: questionError } = await getQuestionByCode(answer.questionCode);
      if (questionError) continue;

      const answerRecord = {
        submission_id: submissionId,
        question_id: question.id,
      };

      if (answer.value !== undefined && answer.value !== null) {
        answerRecord.answer_value = String(answer.value);
      }

      if (answer.number !== undefined && answer.number !== null) {
        answerRecord.answer_number = answer.number;
      }

      if (answer.date !== undefined && answer.date !== null) {
        answerRecord.answer_date = answer.date;
      }

      if (answer.boolean !== undefined && answer.boolean !== null) {
        answerRecord.answer_boolean = answer.boolean;
      }

      if (answer.notes) {
        answerRecord.notes = answer.notes;
      }

      answerRecords.push(answerRecord);
    }

    const { data, error } = await supabase
      .from('submission_answers')
      .upsert(answerRecords, {
        onConflict: 'submission_id,question_id',
      });

    if (error) throw error;

    // Recalculate completion percentage
    await recalculateCompletionPercentage(submissionId);

    return { success: true, data };
  } catch (error) {
    console.error('Save batch answers error:', error);
    return { success: false, error: error.message };
  }
}

/**
 * Export submission data to CSV format
 */
async function exportSubmissionToCSV(submissionId) {
  try {
    const { data: submission, error: submissionError } = await getSubmissionById(submissionId);
    if (submissionError) throw submissionError;

    const { data: answers, error: answersError } = await getSubmissionAnswers(submissionId);
    if (answersError) throw answersError;

    // Build CSV content
    let csv = 'Category,Question Code,Question,Answer,Unit,Notes\n';

    for (const answer of answers) {
      const category = answer.submission_questions?.category_id || '';
      const questionCode = answer.submission_questions?.question_code || '';
      const questionText = answer.submission_questions?.question_text || '';
      const unit = answer.submission_questions?.unit || '';
      const notes = answer.notes || '';

      let answerValue = '';
      if (answer.answer_value) answerValue = answer.answer_value;
      else if (answer.answer_number !== null) answerValue = answer.answer_number;
      else if (answer.answer_date) answerValue = answer.answer_date;
      else if (answer.answer_boolean !== null) answerValue = answer.answer_boolean;

      csv += `"${category}","${questionCode}","${questionText}","${answerValue}","${unit}","${notes}"\n`;
    }

    return { success: true, data: csv };
  } catch (error) {
    console.error('Export CSV error:', error);
    return { success: false, error: error.message };
  }
}

// ==================== EXPORT ====================

// Export functions for use in other files
if (typeof module !== 'undefined' && module.exports) {
  module.exports = {
    // Categories
    getSubmissionCategories,
    getCategoryByCode,
    // Questions
    getQuestionsByCategory,
    getQuestionsByCategoryCode,
    getQuestionByCode,
    // Submissions
    createInstitutionalSubmission,
    getInstitutionalSubmissions,
    getSubmissionById,
    updateSubmissionStatus,
    deleteSubmission,
    // Answers
    saveAnswer,
    saveAnswerByCode,
    getSubmissionAnswers,
    getAnswersByCategory,
    deleteAnswer,
    // Progress
    recalculateCompletionPercentage,
    getSubmissionProgress,
    getSubmissionStatistics,
    // Batch
    saveBatchAnswers,
    exportSubmissionToCSV,
  };
}
