# Internal Policy & Procedure Audit Workflow

This document defines the step-by-step execution plan for the primary audit workflow.

## Phase 1: Discovery

### Objective
Build a complete inventory of all existing policies and procedures.

### Steps

1. **Scan Google Drive**
   - Use `gdrive` MCP to list all files in the compliance documents folder
   - Filter for document types: Google Docs, PDFs, Word documents
   - For each document, extract: title, last modified date, file ID, URL
   - Insert into `policies` table with `status = 'discovered'`, `source = 'google_drive'`

2. **Scan Qontext**
   - Use `qontext` MCP to search for BIU-specific compliance documents
   - Cross-reference with Google Drive results to avoid duplicates (match on title similarity)
   - Insert new findings into `policies` table with `source = 'qontext'`

3. **Classify by Topic**
   - Assign each policy a `topic` from the standard categories:
     - `data_protection` — GDPR, data handling, privacy
     - `information_security` — InfoSec policies, access control
     - `financial_compliance` — AML, KYC, regulatory reporting
     - `employment` — HR policies, code of conduct, whistleblowing
     - `business_continuity` — BCP, disaster recovery
     - `vendor_management` — Third-party risk, outsourcing
     - `corporate_governance` — Board policies, conflict of interest
     - `operational_risk` — Incident management, change management
   - Set `sub_issue` for more specific categorization within each topic

4. **Generate Discovery Report**
   - Query `v_policy_summary` view for counts by status
   - Create a Linear ticket summarizing:
     - Total documents found
     - Breakdown by source (Google Drive vs. Qontext)
     - Breakdown by topic
     - Any documents that could not be parsed

### SQL Helpers

```sql
-- Insert discovered policy
INSERT INTO policies (id, title, topic, sub_issue, status, source, source_url, source_file_id, last_modified_at)
VALUES (?, ?, ?, ?, 'discovered', ?, ?, ?, ?);

-- Count by source
SELECT source, COUNT(*) FROM policies GROUP BY source;

-- Find potential duplicates
SELECT p1.title, p2.title, p1.source, p2.source
FROM policies p1
JOIN policies p2 ON p1.id < p2.id
WHERE p1.title LIKE '%' || p2.title || '%'
   OR p2.title LIKE '%' || p1.title || '%';
```

## Phase 2: Gap Analysis

### Objective
Identify missing, outdated, or incomplete policies compared to regulatory requirements.

### Steps

1. **Define Required Policies Checklist**
   - Use the compliance framework reference (see `src/core/compliance-frameworks.md`) to determine which policies must exist
   - Common required policies for a fintech:
     - AML/KYC Policy
     - Data Protection / Privacy Policy
     - Information Security Policy
     - Business Continuity Plan
     - Incident Response Plan
     - Acceptable Use Policy
     - Vendor/Third-Party Risk Management Policy
     - Whistleblowing Policy
     - Code of Conduct
     - Record Retention Policy

2. **Cross-Reference Inventory**
   - For each required policy, check if a matching document exists in the `policies` table
   - If missing: create audit finding with `finding_type = 'missing'`
   - If found: check `last_modified_at` — if >12 months old, `finding_type = 'outdated'`
   - Read document content where possible to assess completeness

3. **Assess Completeness**
   - For each existing policy, check minimum content requirements:
     - Purpose and scope section
     - Roles and responsibilities
     - Procedures / process steps
     - Review schedule
     - Version history
   - If significant sections are missing: `finding_type = 'incomplete'`

4. **Severity Classification**
   - **critical**: Legally required policy is completely missing
   - **high**: Policy exists but is significantly outdated (>24 months) or missing critical sections
   - **medium**: Policy is somewhat outdated (12-24 months) or has minor gaps
   - **low**: Best-practice improvements, formatting issues

5. **Create Batched Linear Tickets**
   - Group findings by topic
   - Create one Linear ticket per topic with all findings listed
   - Tag with severity and include links to source documents

### SQL Helpers

```sql
-- Insert audit finding
INSERT INTO audit_findings (id, policy_id, finding_type, description, severity)
VALUES (?, ?, ?, ?, ?);

-- Get all critical/high findings
SELECT af.*, p.title, p.topic
FROM audit_findings af
LEFT JOIN policies p ON af.policy_id = p.id
WHERE af.severity IN ('critical', 'high')
  AND af.resolved_at IS NULL
ORDER BY af.severity, p.topic;

-- Update policy status after gap identified
UPDATE policies SET status = 'gap_identified', updated_at = CURRENT_TIMESTAMP
WHERE id = ?;
```

## Phase 3: Drafting

### Objective
Produce 95% complete policy drafts for all identified gaps.

### Steps

1. **Prioritize by Severity**
   - Draft critical findings first, then high, medium, low
   - Within each severity level, prioritize by topic

2. **Draft Structure**
   - Each policy draft must follow this structure:
     ```
     [Company Name] — [Policy Title]
     Version: [X.X] | Effective Date: [Date] | Review Date: [Date + 12 months]
     Owner: [Department/Role]
     Approved by: [Pending Legal Review]

     1. Purpose
     2. Scope
     3. Definitions
     4. Policy Statement
     5. Roles & Responsibilities
     6. Procedures
     7. Compliance & Enforcement
     8. Related Documents
     9. Review & Revision History
     ```

3. **Content Guidelines**
   - Use existing approved policies as style reference
   - Match terminology used in other company documents
   - Reference applicable regulations by name and section
   - Keep language clear and actionable — avoid legal jargon where possible
   - Include practical examples where helpful

4. **Version Tracking**
   - Store each draft in `draft_versions`
   - Increment `version_number` for each revision
   - Include `changes_summary` explaining what changed and why

5. **Update Status**
   - Set policy `status = 'drafting'` when work begins
   - Set `status = 'review_pending'` when draft is ready for legal review

### SQL Helpers

```sql
-- Insert draft version
INSERT INTO draft_versions (id, policy_id, version_number, content, changes_summary, status)
VALUES (?, ?, ?, ?, ?, 'draft');

-- Get latest draft for a policy
SELECT * FROM draft_versions
WHERE policy_id = ?
ORDER BY version_number DESC
LIMIT 1;

-- Update policy to review pending
UPDATE policies SET status = 'review_pending', updated_at = CURRENT_TIMESTAMP
WHERE id = ?;
```

## Phase 4: Consistency Review

### Objective
Ensure all policies are internally consistent.

### Checks
1. **Terminology alignment** — Same concepts use same terms across documents
2. **Cross-references** — All references to other policies point to documents that exist
3. **No contradictions** — No policy states something that conflicts with another
4. **Date alignment** — Review dates and effective dates are consistent
5. **Role alignment** — Roles and responsibilities don't conflict between policies
