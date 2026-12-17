-- TR Rankings Supabase Database Schema
-- Run this SQL in your Supabase project's SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create institutions table
CREATE TABLE institutions (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  country TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  phone TEXT,
  address TEXT,
  website TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create users table (linked to institutions)
CREATE TABLE users (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  institution_id UUID REFERENCES institutions(id) ON DELETE CASCADE,
  email TEXT UNIQUE NOT NULL,
  full_name TEXT NOT NULL,
  role TEXT DEFAULT 'viewer' CHECK (role IN ('admin', 'editor', 'viewer')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create data_submissions table (for institutional data)
CREATE TABLE data_submissions (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  institution_id UUID REFERENCES institutions(id) ON DELETE CASCADE,
  submitted_by UUID REFERENCES users(id),
  academic_year INTEGER NOT NULL,
  academic_reputation DECIMAL(5,2),
  employer_reputation DECIMAL(5,2),
  faculty_reputation DECIMAL(5,2),
  student_reputation DECIMAL(5,2),
  faculty_student_ratio DECIMAL(5,2),
  international_faculty_percentage DECIMAL(5,2),
  international_students_percentage DECIMAL(5,2),
  additional_notes TEXT,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected', 'review')),
  submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  reviewed_at TIMESTAMP WITH TIME ZONE,
  reviewed_by UUID REFERENCES users(id)
);

-- Create visitor_submissions table (for students and visitors)
CREATE TABLE visitor_submissions (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  visitor_type TEXT NOT NULL CHECK (visitor_type IN ('student', 'visitor')),
  full_name TEXT NOT NULL,
  email TEXT NOT NULL,
  institution_name TEXT NOT NULL,
  notes TEXT,
  submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  auth_user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL
);

-- Create contacts table
CREATE TABLE contacts (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  institution_id UUID REFERENCES institutions(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  role TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT,
  is_primary BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create settings table for institution preferences
CREATE TABLE institution_settings (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  institution_id UUID REFERENCES institutions(id) ON DELETE CASCADE UNIQUE,
  notification_preferences JSONB DEFAULT '{"email": true, "sms": false}',
  data_visibility JSONB DEFAULT '{"public": false, "peer": true}',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE institutions ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE data_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE contacts ENABLE ROW LEVEL SECURITY;
ALTER TABLE institution_settings ENABLE ROW LEVEL SECURITY;

-- RLS Policies for institutions
CREATE POLICY "Users can view their own institution"
  ON institutions
  FOR SELECT
  USING (
    id IN (
      SELECT institution_id FROM users WHERE email = auth.email()
    )
  );

CREATE POLICY "Users can update their own institution"
  ON institutions
  FOR UPDATE
  USING (
    id IN (
      SELECT institution_id FROM users WHERE email = auth.email()
    )
  );

-- RLS Policies for users
CREATE POLICY "Users can view users from their institution"
  ON users
  FOR SELECT
  USING (
    institution_id IN (
      SELECT institution_id FROM users WHERE email = auth.email()
    )
  );

CREATE POLICY "Admins can manage users"
  ON users
  FOR ALL
  USING (
    email = auth.email() AND role = 'admin'
  );

-- RLS Policies for data_submissions
CREATE POLICY "Users can view their institution's submissions"
  ON data_submissions
  FOR SELECT
  USING (
    institution_id IN (
      SELECT institution_id FROM users WHERE email = auth.email()
    )
  );

CREATE POLICY "Users can create submissions for their institution"
  ON data_submissions
  FOR INSERT
  WITH CHECK (
    institution_id IN (
      SELECT institution_id FROM users WHERE email = auth.email()
    )
  );

CREATE POLICY "Users can update their own submissions"
  ON data_submissions
  FOR UPDATE
  USING (
    submitted_by IN (
      SELECT id FROM users WHERE email = auth.email()
    )
  );

-- RLS Policies for contacts
CREATE POLICY "Users can view their institution's contacts"
  ON contacts
  FOR SELECT
  USING (
    institution_id IN (
      SELECT institution_id FROM users WHERE email = auth.email()
    )
  );

CREATE POLICY "Users can manage their institution's contacts"
  ON contacts
  FOR ALL
  USING (
    institution_id IN (
      SELECT institution_id FROM users WHERE email = auth.email()
    )
  );

-- RLS Policies for institution_settings
CREATE POLICY "Users can view their institution's settings"
  ON institution_settings
  FOR SELECT
  USING (
    institution_id IN (
      SELECT institution_id FROM users WHERE email = auth.email()
    )
  );

CREATE POLICY "Users can update their institution's settings"
  ON institution_settings
  FOR UPDATE
  USING (
    institution_id IN (
      SELECT institution_id FROM users WHERE email = auth.email()
    )
  );

-- RLS Policies for visitor_submissions
CREATE POLICY "Anyone can insert visitor submissions"
  ON visitor_submissions
  FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Users can view their own visitor submissions"
  ON visitor_submissions
  FOR SELECT
  USING (
    auth_user_id = auth.uid()
  );

-- Create indexes for better performance
CREATE INDEX idx_institutions_email ON institutions(email);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_institution ON users(institution_id);
CREATE INDEX idx_data_submissions_institution ON data_submissions(institution_id);
CREATE INDEX idx_data_submissions_status ON data_submissions(status);
CREATE INDEX idx_contacts_institution ON contacts(institution_id);

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for updated_at
CREATE TRIGGER update_institutions_updated_at
  BEFORE UPDATE ON institutions
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_users_updated_at
  BEFORE UPDATE ON users
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_contacts_updated_at
  BEFORE UPDATE ON contacts
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_institution_settings_updated_at
  BEFORE UPDATE ON institution_settings
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Insert sample institution (for testing)
INSERT INTO institutions (name, country, email, phone, website)
VALUES ('TR Rankings Demo University', 'India', 'demo@trranking.com', '+91 123 456 7890', 'https://trranking.com')
ON CONFLICT (email) DO NOTHING;

-- Insert sample user
INSERT INTO users (institution_id, email, full_name, role)
SELECT id, 'admin@trranking.com', 'TR Admin', 'admin'
FROM institutions
WHERE email = 'demo@trranking.com'
ON CONFLICT (email) DO NOTHING;
