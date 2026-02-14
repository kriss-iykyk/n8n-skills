# Compliance Knowledge Base Workflow

This document defines how the agent acts as an always-available compliance expert for staff.

## Overview

The knowledge base function runs continuously alongside audit work. Any staff member can ask compliance questions via Slack and receive accurate, policy-grounded answers.

## Answering Questions

### Step 1: Receive Question

Monitor designated Slack channel(s) for compliance questions. When a question arrives:
1. Log the question in the `compliance_questions` table
2. Record: `slack_user_id`, `slack_channel_id`, `slack_message_ts`, `question`

### Step 2: Research Answer

1. Search the `policies` table for relevant approved policies
2. Read the full policy documents from Google Drive or Qontext
3. Find the specific section(s) that address the question
4. If multiple policies are relevant, cross-reference them

### Step 3: Compose Response

Response structure:

```
Based on our [Policy Name] (Section X.X):

[Direct answer to the question]

[Relevant details or caveats]

📄 Source: [Policy Name], Version X.X, Section X.X
```

Guidelines:
- Always cite the specific policy and section
- Use clear, plain language
- Frame as "per our internal policy" — never as legal advice
- If the answer involves nuance, present the policy position and suggest the person consult with the legal team for their specific situation
- If the policy is outdated, note this: "Note: This policy was last reviewed on [date] and may be under revision."

### Step 4: Log Answer

Update the `compliance_questions` record:
- Set `answer` with the response provided
- Set `policy_references` with the policies cited (JSON array of policy IDs)

### Step 5: Identify Gaps

If the question cannot be answered by existing policies:
1. Set `revealed_gap = 1` in the questions table
2. Create a new audit finding:
   - `finding_type = 'missing'` or `'incomplete'`
   - `description` referencing the unanswered question
   - `severity` based on the nature of the gap
3. Link the finding to the question record
4. Respond to the questioner:

```
That's a great question. I wasn't able to find a specific policy that covers this topic. I've flagged it for our compliance team to address.

In the meantime, I'd recommend reaching out to [relevant team/person] for guidance on this specific situation.

🔖 This has been logged as a compliance finding for follow-up.
```

## Common Question Categories

Track questions by category to identify patterns:

| Category | Example Questions |
|----------|-------------------|
| Data handling | "Can I share customer data with a vendor?" |
| Access control | "Who can access the production database?" |
| Incident reporting | "What do I do if I suspect a data breach?" |
| Travel & expenses | "What's our policy on business travel approval?" |
| Remote work | "What are the security requirements for WFH?" |
| Vendor usage | "Can I sign up for a new SaaS tool?" |

## SQL Helpers

```sql
-- Log incoming question
INSERT INTO compliance_questions (id, slack_user_id, slack_channel_id, slack_message_ts, question)
VALUES (?, ?, ?, ?, ?);

-- Update with answer
UPDATE compliance_questions
SET answer = ?, policy_references = ?
WHERE id = ?;

-- Mark as revealing a gap
UPDATE compliance_questions
SET revealed_gap = 1, finding_id = ?
WHERE id = ?;

-- Find frequently asked topics (for identifying policy gaps)
SELECT
  COUNT(*) as question_count,
  SUM(revealed_gap) as gap_count
FROM compliance_questions
GROUP BY slack_channel_id
ORDER BY question_count DESC;

-- Questions that revealed gaps
SELECT cq.*, af.severity, af.description as finding_description
FROM compliance_questions cq
JOIN audit_findings af ON cq.finding_id = af.id
WHERE cq.revealed_gap = 1
ORDER BY cq.created_at DESC;
```

## Metrics

Track knowledge base effectiveness:
- **Response rate**: % of questions answered vs. flagged as gaps
- **Policy coverage**: Which topics generate the most questions
- **Gap discovery rate**: How many questions reveal new policy gaps
- **Repeat questions**: Frequently asked questions that might need better documentation
