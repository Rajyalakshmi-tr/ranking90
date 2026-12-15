# TR Rankings - QS-Style Data Submission System

## Overview

The TR Rankings now includes a comprehensive data submission system modeled after the QS Hub structure. This system allows institutions to submit detailed data across 15 categories with 60+ questions, following international university ranking standards.

## Features

### 1. **15 Data Categories**
Similar to QS Hub, the system includes:

1. **International Faculty & Staff** - Faculty mobility, international staff counts
2. **International Students** - Student enrollment, exchange programs
3. **Academic Reputation** - Survey data, peer recognition
4. **Employer Reputation** - Employer surveys, graduate outcomes
5. **Faculty Student Ratio** - FTE calculations, class sizes
6. **Citations per Faculty** - Research metrics, H-index
7. **International Research Network** - Collaborations, joint publications
8. **Sustainability** - Environmental metrics, certifications
9. **Employment Outcomes** - Graduate employment rates, salaries
10. **Teaching & Learning** - Student satisfaction, teaching quality
11. **Research Impact** - Research income, PhD awards
12. **Diversity & Inclusion** - Gender ratios, diversity metrics
13. **Facilities & Infrastructure** - Library, labs, campus size
14. **Innovation & Technology Transfer** - Patents, spin-offs, licenses
15. **Alumni Engagement** - Alumni network, donation rates

### 2. **60+ Data Questions**
Each category contains multiple questions with:
- Different data types (number, percentage, text, date, boolean)
- Validation rules (min/max values)
- Help text and guidance
- Optional notes field
- Required/optional flags

### 3. **Progress Tracking**
- Real-time completion percentage per category
- Overall submission progress bar
- Visual indicators for completed questions
- Status tracking (draft, submitted, under review, approved)

### 4. **Data Validation**
- Client-side validation for all inputs
- Server-side validation via Supabase
- Min/max value enforcement
- Required field checking
- Data type validation

### 5. **Export Functionality**
- Export submission data to CSV format
- Include all questions, answers, and notes
- Compatible with Excel and other tools

## File Structure

```
C:\ranking90\
├── qs-style-database-schema.sql      # Complete database schema
├── qs-style-supabase-client.js       # Supabase functions for data submission
├── data-submission.html              # QS-style data submission interface
├── dashboard.html                    # Main dashboard (updated with link)
└── QS_STYLE_DATA_SUBMISSION_GUIDE.md # This guide
```

## Database Schema

### Tables

#### 1. `submission_categories`
Stores data submission categories:
- `id` - UUID primary key
- `code` - Unique category code (e.g., 'int_faculty')
- `name` - Display name
- `description` - Category description
- `display_order` - Sort order
- `is_active` - Active status

#### 2. `submission_questions`
Stores individual questions:
- `id` - UUID primary key
- `category_id` - Link to category
- `question_code` - Unique question code
- `question_text` - Question text
- `question_type` - Type (number, percentage, text, date, boolean)
- `data_type` - Data type (integer, decimal, string, date, boolean)
- `is_required` - Required flag
- `validation_min` - Minimum value
- `validation_max` - Maximum value
- `display_order` - Sort order
- `help_text` - Help text
- `unit` - Unit of measurement

#### 3. `institutional_data_submissions`
Main submission records:
- `id` - UUID primary key
- `institution_id` - Link to institution
- `academic_year` - Academic year
- `submission_type` - Type (full, partial, update)
- `status` - Status (draft, submitted, under_review, approved, rejected)
- `submitted_by` - User who submitted
- `submitted_at` - Submission timestamp
- `reviewed_by` - User who reviewed
- `reviewed_at` - Review timestamp
- `review_notes` - Review comments
- `completion_percentage` - Completion progress

#### 4. `submission_answers`
Stores answers to questions:
- `id` - UUID primary key
- `submission_id` - Link to submission
- `question_id` - Link to question
- `answer_value` - Text answer
- `answer_number` - Numeric answer
- `answer_date` - Date answer
- `answer_boolean` - Boolean answer
- `notes` - Additional notes
- `verified` - Verification status
- `verified_by` - User who verified
- `verified_at` - Verification timestamp

### Database Functions

#### `calculate_completion_percentage(submission_id)`
Calculates the completion percentage for a submission based on required questions answered.

#### `get_submission_progress(submission_id)`
Returns progress data for each category:
- Category code and name
- Total questions per category
- Answered questions per category
- Completion percentage per category

## Supabase Client Functions

### Categories
- `getSubmissionCategories()` - Get all active categories
- `getCategoryByCode(code)` - Get category by code

### Questions
- `getQuestionsByCategory(categoryId)` - Get questions for a category
- `getQuestionsByCategoryCode(categoryCode)` - Get questions by category code
- `getQuestionByCode(questionCode)` - Get question by code

### Submissions
- `createInstitutionalSubmission(academicYear, type)` - Create new submission
- `getInstitutionalSubmissions()` - Get all institution submissions
- `getSubmissionById(submissionId)` - Get submission by ID
- `updateSubmissionStatus(submissionId, status, notes)` - Update submission status
- `deleteSubmission(submissionId)` - Delete submission

### Answers
- `saveAnswer(submissionId, questionId, data)` - Save single answer
- `saveAnswerByCode(submissionId, questionCode, data)` - Save answer by code
- `getSubmissionAnswers(submissionId)` - Get all answers for submission
- `getAnswersByCategory(submissionId, categoryId)` - Get answers by category
- `deleteAnswer(submissionId, questionId)` - Delete answer

### Progress
- `recalculateCompletionPercentage(submissionId)` - Recalculate progress
- `getSubmissionProgress(submissionId)` - Get progress by category
- `getSubmissionStatistics(submissionId)` - Get overall statistics

### Batch Operations
- `saveBatchAnswers(submissionId, answers)` - Save multiple answers
- `exportSubmissionToCSV(submissionId)` - Export to CSV format

## Setup Instructions

### Step 1: Run the Database Schema

1. Go to your Supabase project's SQL Editor
2. Open `qs-style-database-schema.sql`
3. Copy and paste the entire SQL
4. Click "Run" to execute
5. Verify all tables and functions are created

### Step 2: Update Supabase Client

1. Open `supabase-client.js`
2. Ensure your Supabase URL and anon key are configured
3. Open `qs-style-supabase-client.js`
4. It will automatically use the same Supabase client

### Step 3: Access the Data Submission Page

1. Open `data-submission.html` in your browser
2. Login through the portal if not authenticated
3. Select an academic year
4. Click "Create New Submission"
5. Navigate through categories using the sidebar
6. Fill in questions and click "Save" for each

### Step 4: Submit Data

1. Complete all required questions
2. Review your progress in the top bar
3. Click "Export CSV" to download your data
4. Click "Submit" when ready to submit
5. Your submission will be marked as "submitted"

## Usage Guide

### Creating a New Submission

1. Select academic year from dropdown
2. Click "+ Create New Submission"
3. A new submission record is created in draft status
4. Navigate to categories to fill in data

### Filling in Questions

1. Click on a category in the sidebar
2. Questions load in the main content area
3. Fill in the required fields (marked with *)
4. Add optional notes if needed
5. Click "Save" for each question
6. The card turns green when completed

### Progress Tracking

- Overall progress shown in top bar
- Category progress shown in sidebar
- Visual indicators for completed questions
- Progress updates automatically after saving

### Exporting Data

1. Click "Export CSV" button
2. CSV file downloads automatically
3. Contains all questions, answers, and notes
4. Can be opened in Excel or other tools

### Submitting Data

1. Ensure all required questions are answered
2. Review overall progress (aim for 100%)
3. Click "Submit" button
4. Confirm submission
5. Status changes to "submitted"
6. Cannot be modified after submission

## Question Types

### Number
- Integer or decimal values
- Has min/max validation
- Example: Total faculty count

### Percentage
- Values between 0-100
- Step of 0.1 allowed
- Example: International faculty percentage

### Text
- Free-form text input
- Used for names, descriptions
- Example: Institution name

### Date
- Date picker
- Format: YYYY-MM-DD
- Example: Submission date

### Boolean
- Yes/No dropdown
- Stored as true/false
- Example: Has sustainability certification

## Security Features

### Row Level Security (RLS)
- Users can only access their institution's data
- Categories and questions are public read-only
- Submissions and answers are institution-isolated
- Status changes require appropriate permissions

### Data Validation
- Client-side validation for immediate feedback
- Server-side validation via Supabase
- Type checking on all inputs
- Range validation for numeric fields

### Audit Trail
- All submissions tracked with timestamps
- User who submitted recorded
- Review information captured
- Answer modification timestamps

## Customization

### Adding New Categories

```sql
INSERT INTO submission_categories (code, name, description, display_order)
VALUES ('new_category', 'New Category', 'Description', 16);
```

### Adding New Questions

```sql
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, display_order)
SELECT
  id,
  'new_question',
  'Question text',
  'number',
  'integer',
  TRUE,
  1
FROM submission_categories
WHERE code = 'new_category';
```

### Modifying Validation Rules

```sql
UPDATE submission_questions
SET validation_min = 0,
    validation_max = 100
WHERE question_code = 'your_question_code';
```

## Integration with Existing System

### Link from Dashboard
The dashboard now includes a link to the QS-style data submission:
- Navigate to "QS-Style Data Submission" in sidebar
- Opens `data-submission.html`

### Link from Portal
Users can access after login:
- Login through `portal.html`
- Redirected to `dashboard.html`
- Navigate to data submission

### Existing Data Submission
The old "Quick Data Form" is still available:
- Simple form for basic data
- Uses the original `data_submissions` table
- Good for quick updates

## Data Flow

```
User Login → Dashboard → Data Submission Page
                    ↓
            Select/Create Submission
                    ↓
            Navigate Categories
                    ↓
            Fill Questions → Save Answers
                    ↓
            Track Progress
                    ↓
            Export CSV (optional)
                    ↓
            Submit for Review
                    ↓
            Admin Review
                    ↓
            Approved/Rejected
```

## Best Practices

1. **Save Frequently** - Save each question as you complete it
2. **Review Progress** - Check completion percentage regularly
3. **Export Before Submit** - Keep a local copy of your data
4. **Use Notes** - Add context for complex answers
5. **Validate Data** - Ensure data is accurate before submission
6. **Contact Support** - Reach out if you encounter issues

## Troubleshooting

### Issue: Categories not loading
- Check Supabase connection
- Verify schema is executed
- Check console for errors

### Issue: Save not working
- Ensure submission is created
- Check user authentication
- Verify RLS policies

### Issue: Progress not updating
- Refresh the page
- Check for console errors
- Verify database function exists

### Issue: Export failing
- Ensure submission has data
- Check browser console
- Verify CSV generation function

## Future Enhancements

Potential improvements:
- Add file upload for supporting documents
- Implement auto-save functionality
- Add data visualization for submissions
- Create comparison tools year-over-year
- Add bulk import from CSV
- Implement review workflow for admins
- Add email notifications
- Create data history/audit logs
- Add multilingual support
- Implement advanced analytics

## Support

For issues or questions:
- Email: admin@trranking.com
- Supabase Documentation: https://supabase.com/docs
- QS Hub Reference: https://qs-hub.qs.com

## Summary

The QS-style data submission system provides:
- ✅ 15 comprehensive data categories
- ✅ 60+ detailed questions
- ✅ Real-time progress tracking
- ✅ Data validation
- ✅ CSV export
- ✅ Secure RLS policies
- ✅ Professional UI matching TR Rankings brand
- ✅ Mobile-responsive design
- ✅ Complete Supabase integration

The system is production-ready and can be deployed immediately after running the database schema and configuring Supabase credentials.
