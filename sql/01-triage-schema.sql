CREATE SCHEMA IF NOT EXISTS triage;

CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE IF NOT EXISTS triage.issues (
  id BIGSERIAL PRIMARY KEY,
  repo_owner TEXT NOT NULL,
  repo_name TEXT NOT NULL,
  repo_full_name TEXT NOT NULL,
  issue_number BIGINT NOT NULL,
  issue_id BIGINT NOT NULL,
  title TEXT NOT NULL,
  body TEXT,
  cleaned_body TEXT,
  author_login TEXT,
  author_id BIGINT,
  issue_url TEXT,
  labels JSONB DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ,
  hash TEXT,
  is_duplicate BOOLEAN DEFAULT FALSE,
  duplicate_issue_number BIGINT,
  classification TEXT,
  urgency TEXT,
  priority_score INTEGER,
  priority_label TEXT,
  response_status TEXT,
  response_comment_id BIGINT,
  raw_payload JSONB,
  processed_at TIMESTAMPTZ,
  inserted_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE (repo_full_name, issue_number)
);

CREATE INDEX IF NOT EXISTS idx_issues_repo_number
  ON triage.issues (repo_full_name, issue_number);

CREATE INDEX IF NOT EXISTS idx_issues_hash
  ON triage.issues (hash);

CREATE INDEX IF NOT EXISTS idx_issues_cleaned_body_trgm
  ON triage.issues USING GIN (cleaned_body gin_trgm_ops);

CREATE TABLE IF NOT EXISTS triage.issue_logs (
  id BIGSERIAL PRIMARY KEY,
  issue_id BIGINT REFERENCES triage.issues(id) ON DELETE CASCADE,
  stage TEXT NOT NULL,
  input JSONB,
  output JSONB,
  decision TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS triage.issue_responses (
  id BIGSERIAL PRIMARY KEY,
  issue_id BIGINT REFERENCES triage.issues(id) ON DELETE CASCADE,
  response_body TEXT NOT NULL,
  response_type TEXT NOT NULL,
  posted_at TIMESTAMPTZ,
  github_comment_id BIGINT,
  success BOOLEAN DEFAULT FALSE,
  error TEXT
);

CREATE TABLE IF NOT EXISTS triage.issue_errors (
  id BIGSERIAL PRIMARY KEY,
  workflow_name TEXT,
  node_name TEXT,
  error_message TEXT,
  stack TEXT,
  payload JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
