-- TR Rankings Supabase Database Schema
-- Run this SQL in your Supabase project's SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create data_submissions table (for student and visitor submissions)
CREATE TABLE IF NOT EXISTS data_submissions (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  visitor_type TEXT NOT NULL CHECK (visitor_type IN ('student', 'visitor')),
  full_name TEXT NOT NULL,
  email TEXT NOT NULL,
  institution_name TEXT NOT NULL,
  notes TEXT,
  submitted_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  auth_user_id UUID REFERENCES auth.users(id) ON DELETE SET NULL
);

-- Enable Row Level Security
ALTER TABLE data_submissions ENABLE ROW LEVEL SECURITY;

-- RLS Policies for data_submissions
CREATE POLICY "Anyone can insert data submissions"
  ON data_submissions
  FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Users can view their own data submissions"
  ON data_submissions
  FOR SELECT
  USING (
    auth_user_id = auth.uid()
  );

-- Create index for better performance
CREATE INDEX IF NOT EXISTS idx_data_submissions_email ON data_submissions(email);
CREATE INDEX IF NOT EXISTS idx_data_submissions_institution ON data_submissions(institution_name);
CREATE INDEX IF NOT EXISTS idx_data_submissions_visitor_type ON data_submissions(visitor_type);
