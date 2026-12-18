-- TR Rankings Supabase Database Schema
-- Run this SQL in your Supabase project's SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create access_requests table
CREATE TABLE IF NOT EXISTS access_requests (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL,
  institution TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('student', 'visitor')),
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  reviewed_at TIMESTAMP WITH TIME ZONE,
  reviewed_by TEXT
);

-- Create data_submissions table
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
ALTER TABLE access_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE data_submissions ENABLE ROW LEVEL SECURITY;

-- Drop overly permissive policies if they already exist
DROP POLICY IF EXISTS "Anyone can insert access requests" ON access_requests;
DROP POLICY IF EXISTS "Anyone can view access requests" ON access_requests;
DROP POLICY IF EXISTS "Anyone can insert data submissions" ON data_submissions;
DROP POLICY IF EXISTS "Users can view their own data submissions" ON data_submissions;

-- RLS Policies for access_requests (public can only submit; no public SELECT)
CREATE POLICY "Allow public access request insert"
  ON access_requests
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

-- RLS Policies for data_submissions (only logged-in users can insert & view their own rows)
CREATE POLICY "Authenticated users can insert data submissions"
  ON data_submissions
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = auth_user_id);

CREATE POLICY "Users can view their own data submissions"
  ON data_submissions
  FOR SELECT
  TO authenticated
  USING (auth.uid() = auth_user_id);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_access_requests_email ON access_requests(email);
CREATE INDEX IF NOT EXISTS idx_access_requests_status ON access_requests(status);
CREATE INDEX IF NOT EXISTS idx_access_requests_role ON access_requests(role);
CREATE INDEX IF NOT EXISTS idx_data_submissions_email ON data_submissions(email);
CREATE INDEX IF NOT EXISTS idx_data_submissions_institution ON data_submissions(institution_name);
CREATE INDEX IF NOT EXISTS idx_data_submissions_visitor_type ON data_submissions(visitor_type);