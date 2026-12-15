-- TR Rankings - QS-Style Comprehensive Data Submission Schema
-- This schema mirrors the QS Hub data submission structure

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- DATA SUBMISSION CATEGORIES AND QUESTIONS
-- ============================================================================

-- Create submission_categories table (similar to QS Hub categories)
CREATE TABLE submission_categories (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  code TEXT UNIQUE NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  display_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create submission_questions table (individual questions within categories)
CREATE TABLE submission_questions (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  category_id UUID REFERENCES submission_categories(id) ON DELETE CASCADE,
  question_code TEXT UNIQUE NOT NULL,
  question_text TEXT NOT NULL,
  question_type TEXT NOT NULL CHECK (question_type IN ('number', 'percentage', 'text', 'date', 'boolean', 'select')),
  data_type TEXT CHECK (data_type IN ('integer', 'decimal', 'string', 'date', 'boolean')),
  is_required BOOLEAN DEFAULT FALSE,
  validation_min DECIMAL,
  validation_max DECIMAL,
  display_order INTEGER DEFAULT 0,
  help_text TEXT,
  unit TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- INSTITUTIONAL DATA SUBMISSIONS
-- ============================================================================

-- Create institutional_data_submissions table (main submission record)
CREATE TABLE institutional_data_submissions (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  institution_id UUID REFERENCES institutions(id) ON DELETE CASCADE,
  academic_year INTEGER NOT NULL,
  submission_type TEXT DEFAULT 'full' CHECK (submission_type IN ('full', 'partial', 'update')),
  status TEXT DEFAULT 'draft' CHECK (status IN ('draft', 'submitted', 'under_review', 'approved', 'rejected', 'resubmission_required')),
  submitted_by UUID REFERENCES users(id),
  submitted_at TIMESTAMP WITH TIME ZONE,
  reviewed_by UUID REFERENCES users(id),
  reviewed_at TIMESTAMP WITH TIME ZONE,
  review_notes TEXT,
  completion_percentage INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create submission_answers table (answers to individual questions)
CREATE TABLE submission_answers (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  submission_id UUID REFERENCES institutional_data_submissions(id) ON DELETE CASCADE,
  question_id UUID REFERENCES submission_questions(id) ON DELETE CASCADE,
  answer_value TEXT,
  answer_number DECIMAL(20,6),
  answer_date DATE,
  answer_boolean BOOLEAN,
  notes TEXT,
  verified BOOLEAN DEFAULT FALSE,
  verified_by UUID REFERENCES users(id),
  verified_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(submission_id, question_id)
);

-- ============================================================================
-- REFERENCE DATA - QS-STYLE CATEGORIES
-- ============================================================================

-- Insert submission categories (similar to QS Hub structure)
INSERT INTO submission_categories (code, name, description, display_order) VALUES
('int_faculty', 'International Faculty & Staff', 'Data on international faculty members and staff', 1),
('int_students', 'International Students', 'Data on international student enrollment and mobility', 2),
('academic_rep', 'Academic Reputation', 'Academic reputation survey data and institutional metrics', 3),
('employer_rep', 'Employer Reputation', 'Employer reputation survey data and graduate outcomes', 4),
('faculty_ratio', 'Faculty Student Ratio', 'Ratio of faculty to students across the institution', 5),
('citations', 'Citations per Faculty', 'Research citation metrics and performance indicators', 6),
('int_research', 'International Research Network', 'International research collaboration and partnerships', 7),
('sustainability', 'Sustainability', 'Environmental and social sustainability metrics', 8),
('employment', 'Employment Outcomes', 'Graduate employment rates and career outcomes', 9),
('teaching', 'Teaching & Learning', 'Teaching quality and learning environment metrics', 10),
('research', 'Research Impact', 'Research funding, publications, and impact metrics', 11),
('diversity', 'Diversity & Inclusion', 'Institutional diversity and inclusion metrics', 12),
('facilities', 'Facilities & Infrastructure', 'Campus facilities and infrastructure data', 13),
('innovation', 'Innovation & Technology Transfer', 'Technology transfer and innovation metrics', 14),
('alumni', 'Alumni Engagement', 'Alumni network and engagement metrics', 15);

-- ============================================================================
-- DETAILED QUESTIONS FOR EACH CATEGORY
-- ============================================================================

-- International Faculty & Staff Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order, help_text)
SELECT
  id,
  'total_faculty',
  'Total number of faculty members (full-time equivalent)',
  'number',
  'integer',
  TRUE,
  0,
  NULL,
  'FTE',
  1,
  'Include all full-time and part-time faculty converted to FTE'
FROM submission_categories WHERE code = 'int_faculty';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'international_faculty',
  'Number of international faculty members',
  'number',
  'integer',
  TRUE,
  0,
  NULL,
  'count',
  2,
  'Faculty members with citizenship different from the country of the institution'
FROM submission_categories WHERE code = 'int_faculty';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'international_faculty_pct',
  'Percentage of international faculty',
  'percentage',
  'decimal',
  TRUE,
  0,
  100,
  '%',
  3,
  'Automatically calculated or manually entered'
FROM submission_categories WHERE code = 'int_faculty';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'int_staff_by_country',
  'International staff by country of origin',
  'text',
  'string',
  FALSE,
  NULL,
  NULL,
  NULL,
  4,
  'JSON format: [{"country": "USA", "count": 25}, ...]'
FROM submission_categories WHERE code = 'int_faculty';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'faculty_mobility',
  'Number of faculty participating in international mobility programs',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  5,
  'Faculty on exchange, sabbatical, or international research visits'
FROM submission_categories WHERE code = 'int_faculty';

-- International Students Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'total_students',
  'Total number of enrolled students',
  'number',
  'integer',
  TRUE,
  0,
  NULL,
  'count',
  1,
  'All enrolled students (undergraduate and postgraduate)'
FROM submission_categories WHERE code = 'int_students';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'international_students',
  'Number of international students',
  'number',
  'integer',
  TRUE,
  0,
  NULL,
  'count',
  2,
  'Students with citizenship different from the country of the institution'
FROM submission_categories WHERE code = 'int_students';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'international_students_pct',
  'Percentage of international students',
  'percentage',
  'decimal',
  TRUE,
  0,
  100,
  '%',
  3,
  'Automatically calculated or manually entered'
FROM submission_categories WHERE code = 'int_students';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'int_students_by_country',
  'International students by country of origin',
  'text',
  'string',
  FALSE,
  NULL,
  NULL,
  NULL,
  4,
  'JSON format: [{"country": "China", "count": 500}, ...]'
FROM submission_categories WHERE code = 'int_students';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'student_exchange_in',
  'Number of incoming exchange students',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  5,
  'Students on exchange programs from partner institutions'
FROM submission_categories WHERE code = 'int_students';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'student_exchange_out',
  'Number of outgoing exchange students',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  6,
  'Students sent on exchange programs to partner institutions'
FROM submission_categories WHERE code = 'int_students';

-- Academic Reputation Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'academic_rep_score',
  'Academic Reputation Score',
  'number',
  'decimal',
  TRUE,
  0,
  100,
  'score',
  1,
  'Based on global academic survey responses (0-100)'
FROM submission_categories WHERE code = 'academic_rep';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'survey_responses',
  'Number of academic survey responses received',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  2,
  'Total responses from academics worldwide'
FROM submission_categories WHERE code = 'academic_rep';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'peer_institutions',
  'Number of peer institutions recognizing the university',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  3,
  'Count of peer institutions citing this university'
FROM submission_categories WHERE code = 'academic_rep';

-- Employer Reputation Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'employer_rep_score',
  'Employer Reputation Score',
  'number',
  'decimal',
  TRUE,
  0,
  100,
  'score',
  1,
  'Based on employer survey responses (0-100)'
FROM submission_categories WHERE code = 'employer_rep';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'employer_survey_responses',
  'Number of employer survey responses',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  2,
  'Total responses from employers worldwide'
FROM submission_categories WHERE code = 'employer_rep';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'graduate_employment_rate',
  'Graduate employment rate within 6 months',
  'percentage',
  'decimal',
  TRUE,
  0,
  100,
  '%',
  3,
  'Percentage of graduates employed within 6 months of graduation'
FROM submission_categories WHERE code = 'employer_rep';

-- Faculty Student Ratio Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'faculty_student_ratio',
  'Faculty to Student Ratio',
  'number',
  'decimal',
  TRUE,
  0,
  NULL,
  'ratio',
  1,
  'Ratio expressed as students per faculty (e.g., 15.5)'
FROM submission_categories WHERE code = 'faculty_ratio';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'total_faculty_fte',
  'Total faculty in full-time equivalent',
  'number',
  'decimal',
  TRUE,
  0,
  NULL,
  'FTE',
  2,
  'All academic staff converted to full-time equivalent'
FROM submission_categories WHERE code = 'faculty_ratio';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'total_student_fte',
  'Total students in full-time equivalent',
  'number',
  'decimal',
  TRUE,
  0,
  NULL,
  'FTE',
  3,
  'All students converted to full-time equivalent'
FROM submission_categories WHERE code = 'faculty_ratio';

-- Citations per Faculty Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'citations_per_faculty',
  'Citations per Faculty',
  'number',
  'decimal',
  TRUE,
  0,
  NULL,
  'citations',
  1,
  'Average citations per faculty member over 5 years'
FROM submission_categories WHERE code = 'citations';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'total_citations',
  'Total citations (5-year period)',
  'number',
  'integer',
  TRUE,
  0,
  NULL,
  'count',
  2,
  'Total citations to institution''s publications in last 5 years'
FROM submission_categories WHERE code = 'citations';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'total_publications',
  'Total publications (5-year period)',
  'number',
  'integer',
  TRUE,
  0,
  NULL,
  'count',
  3,
  'Total publications in last 5 years'
FROM submission_categories WHERE code = 'citations';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'h_index',
  'Institution H-Index',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'index',
  4,
  'H-index based on institutional publications'
FROM submission_categories WHERE code = 'citations';

-- International Research Network Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'int_research_score',
  'International Research Network Score',
  'number',
  'decimal',
  TRUE,
  0,
  100,
  'score',
  1,
  'Score based on international research collaboration (0-100)'
FROM submission_categories WHERE code = 'int_research';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'int_collaborations',
  'Number of international research collaborations',
  'number',
  'integer',
  TRUE,
  0,
  NULL,
  'count',
  2,
  'Count of research projects with international partners'
FROM submission_categories WHERE code = 'int_research';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'partner_countries',
  'Number of partner countries for research',
  'number',
  'integer',
  TRUE,
  0,
  NULL,
  'count',
  3,
  'Count of countries with research partnerships'
FROM submission_categories WHERE code = 'int_research';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'joint_publications',
  'Number of joint international publications',
  'number',
  'integer',
  TRUE,
  0,
  NULL,
  'count',
  4,
  'Publications with international co-authors'
FROM submission_categories WHERE code = 'int_research';

-- Sustainability Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'sustainability_score',
  'Sustainability Score',
  'number',
  'decimal',
  TRUE,
  0,
  100,
  'score',
  1,
  'Overall sustainability performance score (0-100)'
FROM submission_categories WHERE code = 'sustainability';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'carbon_footprint',
  'Carbon footprint (tonnes CO2e)',
  'number',
  'decimal',
  FALSE,
  0,
  NULL,
  'tonnes',
  2,
  'Total carbon emissions in tonnes CO2 equivalent'
FROM submission_categories WHERE code = 'sustainability';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'renewable_energy_pct',
  'Percentage of renewable energy used',
  'percentage',
  'decimal',
  FALSE,
  0,
  100,
  '%',
  3,
  'Percentage of energy from renewable sources'
FROM submission_categories WHERE code = 'sustainability';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'sustainability_certifications',
  'Sustainability certifications held',
  'text',
  'string',
  FALSE,
  NULL,
  NULL,
  NULL,
  4,
  'List of sustainability certifications (e.g., ISO 14001, LEED)'
FROM submission_categories WHERE code = 'sustainability';

-- Employment Outcomes Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'employment_outcomes_score',
  'Employment Outcomes Score',
  'number',
  'decimal',
  TRUE,
  0,
  100,
  'score',
  1,
  'Overall employment outcomes score (0-100)'
FROM submission_categories WHERE code = 'employment';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'graduates_employed',
  'Number of graduates employed within 6 months',
  'number',
  'integer',
  TRUE,
  0,
  NULL,
  'count',
  2,
  'Graduates with employment within 6 months of graduation'
FROM submission_categories WHERE code = 'employment';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'graduate_salary_avg',
  'Average graduate starting salary',
  'number',
  'decimal',
  FALSE,
  0,
  NULL,
  'USD',
  3,
  'Average starting salary for graduates (in USD)'
FROM submission_categories WHERE code = 'employment';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'employer_partnerships',
  'Number of employer partnerships',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  4,
  'Active partnerships with employers for recruitment/research'
FROM submission_categories WHERE code = 'employment';

-- Teaching & Learning Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'teaching_score',
  'Teaching Score',
  'number',
  'decimal',
  TRUE,
  0,
  100,
  'score',
  1,
  'Overall teaching quality score (0-100)'
FROM submission_categories WHERE code = 'teaching';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'student_satisfaction',
  'Student satisfaction score',
  'number',
  'decimal',
  FALSE,
  0,
  100,
  'score',
  2,
  'Average student satisfaction score (0-100)'
FROM submission_categories WHERE code = 'teaching';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'class_size_avg',
  'Average class size',
  'number',
  'decimal',
  FALSE,
  0,
  NULL,
  'students',
  3,
  'Average number of students per class'
FROM submission_categories WHERE code = 'teaching';

-- Research Impact Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'research_income',
  'Total research income',
  'number',
  'decimal',
  TRUE,
  0,
  NULL,
  'USD',
  1,
  'Total research funding income (in USD)'
FROM submission_categories WHERE code = 'research';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'research_income_per_faculty',
  'Research income per faculty',
  'number',
  'decimal',
  TRUE,
  0,
  NULL,
  'USD',
  2,
  'Research income divided by number of faculty'
FROM submission_categories WHERE code = 'research';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'phd_awarded',
  'Number of PhDs awarded',
  'number',
  'integer',
  TRUE,
  0,
  NULL,
  'count',
  3,
  'Total PhD degrees awarded in the academic year'
FROM submission_categories WHERE code = 'research';

-- Diversity & Inclusion Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'diversity_score',
  'Diversity & Inclusion Score',
  'number',
  'decimal',
  TRUE,
  0,
  100,
  'score',
  1,
  'Overall diversity and inclusion score (0-100)'
FROM submission_categories WHERE code = 'diversity';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'female_faculty_pct',
  'Percentage of female faculty',
  'percentage',
  'decimal',
  FALSE,
  0,
  100,
  '%',
  2,
  'Percentage of faculty who identify as female'
FROM submission_categories WHERE code = 'diversity';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'female_students_pct',
  'Percentage of female students',
  'percentage',
  'decimal',
  FALSE,
  0,
  100,
  '%',
  3,
  'Percentage of students who identify as female'
FROM submission_categories WHERE code = 'diversity';

-- Facilities & Infrastructure Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'library_resources',
  'Number of library resources (books/journals)',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  1,
  'Total books and journals in library'
FROM submission_categories WHERE code = 'facilities';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'lab_facilities',
  'Number of research laboratories',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  2,
  'Total research laboratories on campus'
FROM submission_categories WHERE code = 'facilities';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'campus_area',
  'Campus area',
  'number',
  'decimal',
  FALSE,
  0,
  NULL,
  'sq_meters',
  3,
  'Total campus area in square meters'
FROM submission_categories WHERE code = 'facilities';

-- Innovation & Technology Transfer Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'patents_filed',
  'Number of patents filed',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  1,
  'Patents filed in the academic year'
FROM submission_categories WHERE code = 'innovation';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'spin_offs_created',
  'Number of spin-off companies created',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  2,
  'Spin-off companies created from university research'
FROM submission_categories WHERE code = 'innovation';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'tech_licenses',
  'Number of technology licenses',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  3,
  'Technology licenses issued to industry'
FROM submission_categories WHERE code = 'innovation';

-- Alumni Engagement Questions
INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'alumni_count',
  'Total number of alumni',
  'number',
  'integer',
  FALSE,
  0,
  NULL,
  'count',
  1,
  'Total living alumni'
FROM submission_categories WHERE code = 'alumni';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'alumni_donation_rate',
  'Alumni donation rate',
  'percentage',
  'decimal',
  FALSE,
  0,
  100,
  '%',
  2,
  'Percentage of alumni who donate'
FROM submission_categories WHERE code = 'alumni';

INSERT INTO submission_questions (category_id, question_code, question_text, question_type, data_type, is_required, validation_min, validation_max, unit, display_order)
SELECT
  id,
  'alumni_network_score',
  'Alumni network strength score',
  'number',
  'decimal',
  FALSE,
  0,
  100,
  'score',
  3,
  'Assessment of alumni network strength (0-100)'
FROM submission_categories WHERE code = 'alumni';

-- ============================================================================
-- ENABLE ROW LEVEL SECURITY
-- ============================================================================

ALTER TABLE submission_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE submission_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE institutional_data_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE submission_answers ENABLE ROW LEVEL SECURITY;

-- RLS Policies - Categories and Questions (public read, admin write)
CREATE POLICY "Anyone can read categories"
  ON submission_categories
  FOR SELECT
  USING (true);

CREATE POLICY "Anyone can read questions"
  ON submission_questions
  FOR SELECT
  USING (true);

-- RLS Policies - Institutional Data Submissions
CREATE POLICY "Users can view their institution submissions"
  ON institutional_data_submissions
  FOR SELECT
  USING (
    institution_id IN (
      SELECT institution_id FROM users WHERE email = auth.email()
    )
  );

CREATE POLICY "Users can create submissions for their institution"
  ON institutional_data_submissions
  FOR INSERT
  WITH CHECK (
    institution_id IN (
      SELECT institution_id FROM users WHERE email = auth.email()
    )
  );

CREATE POLICY "Users can update their own submissions"
  ON institutional_data_submissions
  FOR UPDATE
  USING (
    institution_id IN (
      SELECT institution_id FROM users WHERE email = auth.email()
    )
  );

-- RLS Policies - Submission Answers
CREATE POLICY "Users can view answers for their submissions"
  ON submission_answers
  FOR SELECT
  USING (
    submission_id IN (
      SELECT id FROM institutional_data_submissions
      WHERE institution_id IN (
        SELECT institution_id FROM users WHERE email = auth.email()
      )
    )
  );

CREATE POLICY "Users can create answers for their submissions"
  ON submission_answers
  FOR INSERT
  WITH CHECK (
    submission_id IN (
      SELECT id FROM institutional_data_submissions
      WHERE institution_id IN (
        SELECT institution_id FROM users WHERE email = auth.email()
      )
    )
  );

CREATE POLICY "Users can update their own answers"
  ON submission_answers
  FOR UPDATE
  USING (
    submission_id IN (
      SELECT id FROM institutional_data_submissions
      WHERE institution_id IN (
        SELECT institution_id FROM users WHERE email = auth.email()
      )
    )
  );

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================

CREATE INDEX idx_submission_categories_code ON submission_categories(code);
CREATE INDEX idx_submission_questions_category ON submission_questions(category_id);
CREATE INDEX idx_submission_questions_code ON submission_questions(question_code);
CREATE INDEX idx_institutional_submissions_institution ON institutional_data_submissions(institution_id);
CREATE INDEX idx_institutional_submissions_year ON institutional_data_submissions(academic_year);
CREATE INDEX idx_institutional_submissions_status ON institutional_data_submissions(status);
CREATE INDEX idx_submission_answers_submission ON submission_answers(submission_id);
CREATE INDEX idx_submission_answers_question ON submission_answers(question_id);

-- ============================================================================
-- TRIGGER FOR UPDATED_AT
-- ============================================================================

CREATE TRIGGER update_institutional_submissions_updated_at
  BEFORE UPDATE ON institutional_data_submissions
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_submission_answers_updated_at
  BEFORE UPDATE ON submission_answers
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- FUNCTION TO CALCULATE COMPLETION PERCENTAGE
-- ============================================================================

CREATE OR REPLACE FUNCTION calculate_completion_percentage(submission_id UUID)
RETURNS INTEGER AS $$
DECLARE
  required_questions INTEGER;
  answered_questions INTEGER;
  completion_pct INTEGER;
BEGIN
  -- Count required questions
  SELECT COUNT(*) INTO required_questions
  FROM submission_questions sq
  WHERE sq.is_required = TRUE;

  -- Count answered required questions
  SELECT COUNT(*) INTO answered_questions
  FROM submission_answers sa
  JOIN submission_questions sq ON sa.question_id = sq.id
  WHERE sa.submission_id = submission_id
  AND sq.is_required = TRUE
  AND (
    sa.answer_value IS NOT NULL
    OR sa.answer_number IS NOT NULL
    OR sa.answer_date IS NOT NULL
    OR sa.answer_boolean IS NOT NULL
  );

  -- Calculate percentage
  IF required_questions > 0 THEN
    completion_pct := (answered_questions * 100) / required_questions;
  ELSE
    completion_pct := 0;
  END IF;

  -- Update the submission
  UPDATE institutional_data_submissions
  SET completion_percentage = completion_pct
  WHERE id = submission_id;

  RETURN completion_pct;
END;
$$ LANGUAGE plpgsql;

-- ============================================================================
-- FUNCTION TO GET SUBMISSION PROGRESS BY CATEGORY
-- ============================================================================

CREATE OR REPLACE FUNCTION get_submission_progress(submission_id UUID)
RETURNS TABLE (
  category_code TEXT,
  category_name TEXT,
  total_questions INTEGER,
  answered_questions INTEGER,
  completion_percentage INTEGER
) AS $$
BEGIN
  RETURN QUERY
  SELECT
    sc.code as category_code,
    sc.name as category_name,
    COUNT(sq.id) as total_questions,
    COUNT(sa.id) as answered_questions,
    CASE
      WHEN COUNT(sq.id) > 0 THEN (COUNT(sa.id) * 100) / COUNT(sq.id)
      ELSE 0
    END as completion_percentage
  FROM submission_categories sc
  LEFT JOIN submission_questions sq ON sq.category_id = sc.id
  LEFT JOIN submission_answers sa ON sa.question_id = sq.id AND sa.submission_id = submission_id
  GROUP BY sc.id, sc.code, sc.name
  ORDER BY sc.display_order;
END;
$$ LANGUAGE plpgsql;
