-- Legal/Compliance Agent - Database Schema
-- Initialize with: sqlite3 ./data/compliance_agent.db < src/core/schema.sql

-- Core policy tracking
CREATE TABLE IF NOT EXISTS policies (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  topic TEXT,
  sub_issue TEXT,
  status TEXT NOT NULL DEFAULT 'discovered'
    CHECK (status IN ('discovered', 'gap_identified', 'drafting', 'review_pending', 'approved')),
  source TEXT
    CHECK (source IN ('google_drive', 'qontext', 'drafted')),
  source_url TEXT,
  source_file_id TEXT,
  last_reviewed_at TIMESTAMP,
  last_modified_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Audit findings and gaps
CREATE TABLE IF NOT EXISTS audit_findings (
  id TEXT PRIMARY KEY,
  policy_id TEXT REFERENCES policies(id),
  finding_type TEXT NOT NULL
    CHECK (finding_type IN ('missing', 'outdated', 'incomplete', 'inconsistent')),
  description TEXT NOT NULL,
  severity TEXT NOT NULL DEFAULT 'medium'
    CHECK (severity IN ('critical', 'high', 'medium', 'low')),
  linear_ticket_id TEXT,
  linear_ticket_url TEXT,
  resolved_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Team outreach tracking
CREATE TABLE IF NOT EXISTS outreach (
  id TEXT PRIMARY KEY,
  finding_id TEXT REFERENCES audit_findings(id),
  team TEXT NOT NULL,
  contact_user_id TEXT,
  contact_name TEXT,
  slack_channel_id TEXT,
  slack_message_ts TEXT,
  linear_ticket_id TEXT,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'sent', 'reminded', 'responded', 'closed')),
  message_content TEXT,
  response_content TEXT,
  sent_at TIMESTAMP,
  reminder_sent_at TIMESTAMP,
  response_received_at TIMESTAMP,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Draft versions for tracking iterations
CREATE TABLE IF NOT EXISTS draft_versions (
  id TEXT PRIMARY KEY,
  policy_id TEXT REFERENCES policies(id),
  version_number INTEGER NOT NULL DEFAULT 1,
  content TEXT NOT NULL,
  changes_summary TEXT,
  reviewer_feedback TEXT,
  status TEXT NOT NULL DEFAULT 'draft'
    CHECK (status IN ('draft', 'in_review', 'approved', 'rejected')),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Compliance questions log (for knowledge base)
CREATE TABLE IF NOT EXISTS compliance_questions (
  id TEXT PRIMARY KEY,
  slack_user_id TEXT,
  slack_channel_id TEXT,
  slack_message_ts TEXT,
  question TEXT NOT NULL,
  answer TEXT,
  policy_references TEXT,
  revealed_gap INTEGER DEFAULT 0,
  finding_id TEXT REFERENCES audit_findings(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for common queries
CREATE INDEX IF NOT EXISTS idx_policies_status ON policies(status);
CREATE INDEX IF NOT EXISTS idx_policies_topic ON policies(topic);
CREATE INDEX IF NOT EXISTS idx_findings_severity ON audit_findings(severity);
CREATE INDEX IF NOT EXISTS idx_findings_type ON audit_findings(finding_type);
CREATE INDEX IF NOT EXISTS idx_findings_policy ON audit_findings(policy_id);
CREATE INDEX IF NOT EXISTS idx_outreach_status ON outreach(status);
CREATE INDEX IF NOT EXISTS idx_outreach_finding ON outreach(finding_id);
CREATE INDEX IF NOT EXISTS idx_drafts_policy ON draft_versions(policy_id);
CREATE INDEX IF NOT EXISTS idx_questions_gap ON compliance_questions(revealed_gap);

-- Views for common reporting
CREATE VIEW IF NOT EXISTS v_policy_summary AS
SELECT
  status,
  COUNT(*) as count,
  GROUP_CONCAT(DISTINCT topic) as topics
FROM policies
GROUP BY status;

CREATE VIEW IF NOT EXISTS v_findings_by_severity AS
SELECT
  severity,
  finding_type,
  COUNT(*) as count,
  SUM(CASE WHEN resolved_at IS NOT NULL THEN 1 ELSE 0 END) as resolved_count
FROM audit_findings
GROUP BY severity, finding_type
ORDER BY
  CASE severity
    WHEN 'critical' THEN 1
    WHEN 'high' THEN 2
    WHEN 'medium' THEN 3
    WHEN 'low' THEN 4
  END;

CREATE VIEW IF NOT EXISTS v_outreach_pending AS
SELECT
  o.id,
  o.team,
  o.contact_name,
  o.status,
  o.sent_at,
  o.reminder_sent_at,
  af.description as finding_description,
  af.severity,
  p.title as policy_title
FROM outreach o
JOIN audit_findings af ON o.finding_id = af.id
LEFT JOIN policies p ON af.policy_id = p.id
WHERE o.status NOT IN ('responded', 'closed')
ORDER BY af.severity;

CREATE VIEW IF NOT EXISTS v_audit_progress AS
SELECT
  (SELECT COUNT(*) FROM policies) as total_policies,
  (SELECT COUNT(*) FROM policies WHERE status = 'discovered') as discovered,
  (SELECT COUNT(*) FROM policies WHERE status = 'gap_identified') as gaps_identified,
  (SELECT COUNT(*) FROM policies WHERE status = 'drafting') as drafting,
  (SELECT COUNT(*) FROM policies WHERE status = 'review_pending') as review_pending,
  (SELECT COUNT(*) FROM policies WHERE status = 'approved') as approved,
  (SELECT COUNT(*) FROM audit_findings) as total_findings,
  (SELECT COUNT(*) FROM audit_findings WHERE resolved_at IS NOT NULL) as resolved_findings,
  (SELECT COUNT(*) FROM outreach WHERE status = 'pending') as pending_outreach;
