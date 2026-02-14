# Linear Integration Guide

## Configuration

- **MCP Server**: `@anthropic/linear-mcp-server`
- **Required Env**: `LINEAR_API_KEY`
- **Team ID**: `5c5ffd44-2651-45bf-b4fc-8ca305ea6363` (Agentic Ops)

## Team Setup

The agent operates under the "Agentic Ops" team by default. If a dedicated "Legal/Compliance" team is created, update the team ID in the configuration.

## Ticket Organization

### Labels
Use these labels to categorize tickets:
- `compliance-audit` — General audit work items
- `policy-gap` — Missing or incomplete policies
- `draft-review` — Drafts ready for legal review
- `outreach` — Items requiring team input
- `knowledge-base` — Gaps discovered via Q&A

### Batching Strategy

Create tickets grouped by **topic**, not one per finding. Example:

**Good:**
- "Data Protection Policies — 3 gaps identified" (contains all data protection findings)
- "Information Security Policies — 2 items need review"

**Bad:**
- "Missing GDPR consent policy"
- "Missing data retention policy"
- "Outdated privacy notice"
(Three separate tickets for the same topic)

### Ticket Template

```markdown
## [Topic] — Compliance Audit Findings

**Severity:** [Highest severity among findings]
**Findings:** [Count]

### Findings

1. **[Finding Type]: [Brief Description]**
   - Severity: [critical/high/medium/low]
   - Policy: [Policy title or "Missing"]
   - Details: [Description]

2. **[Finding Type]: [Brief Description]**
   - ...

### Required Actions
- [ ] [Action item 1]
- [ ] [Action item 2]

### Related Documents
- [Link to existing policy if applicable]
- [Link to draft if applicable]
```

## Common Operations

### List Teams
Use to verify team access at startup.

### Create Issue
Create tickets for findings, drafts, and outreach tracking.

Required fields:
- `title`: Descriptive title with topic prefix
- `teamId`: The configured team ID
- `description`: Markdown-formatted description using template above
- `labels`: Appropriate labels from the list above
- `priority`: Map from finding severity (critical→urgent, high→high, medium→medium, low→low)

### Update Issue
Update tickets as work progresses:
- Add comments when drafts are updated
- Update status when findings are resolved
- Link related tickets

### Search Issues
Search existing tickets to avoid duplicates and to reference prior work.
