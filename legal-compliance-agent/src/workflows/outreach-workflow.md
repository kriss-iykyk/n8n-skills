# Team Outreach Workflow

This document defines how the agent communicates with teams to gather input on compliance findings.

## When to Trigger Outreach

Outreach is needed when:
- A finding requires team-specific knowledge to resolve (e.g., confirming a current process)
- A draft policy needs subject matter expert review before legal review
- A policy gap affects a specific team's operations
- Information from discovery is ambiguous and needs clarification

## Outreach Process

### Step 1: Identify Recipients

For each finding or draft requiring input:
1. Determine the responsible team based on policy topic:
   - `data_protection` → Data/Privacy team, Engineering
   - `information_security` → InfoSec, Engineering
   - `financial_compliance` → Finance, Compliance
   - `employment` → HR, People Ops
   - `business_continuity` → Engineering, Operations
   - `vendor_management` → Procurement, Legal
   - `corporate_governance` → Leadership, Legal
   - `operational_risk` → Operations, Engineering
2. Identify the specific contact person if known
3. Record the planned outreach in the `outreach` table with `status = 'pending'`

### Step 2: Send Initial Message

Compose a Slack message with this structure:

```
Hi [Team/Person] 👋

I'm working on a compliance audit and need your input on [brief topic description].

**What I need:** [Specific question or request — be concrete]

**Context:** [1-2 sentences of relevant background]

**Linear ticket:** [Link to the Linear ticket for full details]

Could you take a look and respond by [reasonable date]? Happy to answer any questions.
```

Guidelines:
- Keep messages concise and specific
- Always include the Linear ticket link for context
- State clearly what response is needed
- Set a reasonable response window (3-5 business days for non-urgent, 1-2 for critical)
- Send to the appropriate Slack channel or DM

After sending:
- Record `slack_message_ts` and `slack_channel_id` in the `outreach` table
- Update status to `sent`
- Record `sent_at` timestamp

### Step 3: Follow-Up Reminder

If no response within the specified window:

```
Hi [Team/Person] — friendly follow-up on the compliance item below.

I'm still looking for your input on [topic]. Your perspective would help ensure the policy accurately reflects how [team] operates.

Original message: [link/reference to original message]
Linear ticket: [link]

Please let me know if you have questions or need more context.
```

After sending reminder:
- Update `reminder_sent_at` in the `outreach` table
- Update status to `reminded`

### Step 4: Process Responses

When a response is received:
1. Update `outreach` record:
   - Set `response_content` with summary of feedback
   - Set `response_received_at` timestamp
   - Update status to `responded`
2. Incorporate feedback into the relevant draft
3. Create new draft version with `changes_summary` referencing the feedback
4. If feedback raises new issues, create additional audit findings

### Step 5: Close Outreach

Once feedback has been fully incorporated:
- Update outreach status to `closed`
- Update the associated audit finding if it's resolved

## SQL Helpers

```sql
-- Create outreach record
INSERT INTO outreach (id, finding_id, team, contact_user_id, contact_name, slack_channel_id, linear_ticket_id, status)
VALUES (?, ?, ?, ?, ?, ?, ?, 'pending');

-- Mark as sent
UPDATE outreach
SET status = 'sent', sent_at = CURRENT_TIMESTAMP, slack_message_ts = ?, message_content = ?
WHERE id = ?;

-- Mark as reminded
UPDATE outreach
SET status = 'reminded', reminder_sent_at = CURRENT_TIMESTAMP
WHERE id = ?;

-- Find outreach needing reminders (sent >3 days ago, no reminder yet)
SELECT * FROM outreach
WHERE status = 'sent'
  AND sent_at < datetime('now', '-3 days')
  AND reminder_sent_at IS NULL;

-- Find all pending/open outreach
SELECT * FROM v_outreach_pending;
```

## Escalation

If there is still no response after the reminder:
- Add a comment to the Linear ticket noting the lack of response
- Flag for manual follow-up by the compliance team lead
- Do not send more than one reminder — avoid message fatigue
