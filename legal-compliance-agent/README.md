# Legal/Compliance Agent

An autonomous compliance agent built on Claude Code with MCP integrations. It audits internal policies, drafts missing procedures, and maintains compliance documentation — producing 95% complete outputs for legal team review and sign-off.

Conceived by Romuald Członkowski - [www.aiadvisors.pl/en](https://www.aiadvisors.pl/en)

## Architecture

```
┌─────────────────────────────────────────────────┐
│              Claude Code Agent                   │
│         (CLAUDE.md system instructions)          │
├─────────────────────────────────────────────────┤
│  Workflows:                                      │
│  - Audit (discovery → gap → draft → review)     │
│  - Team Outreach (Slack + Linear)               │
│  - Knowledge Base (Q&A)                         │
├──────────┬──────────┬──────────┬────────────────┤
│  Linear  │  Slack   │  GDrive  │  SQLite        │
│  (MCP)   │  (MCP)   │  (MCP)   │  (MCP)         │
│          │          │          │                │
│  Tasks   │  Comms   │  Docs    │  State         │
└──────────┴──────────┴──────────┴────────────────┘
```

### Interfaces
- **Linear** — Task tracking, batched by topic/sub-issue
- **Slack** — Team communication, outreach, reminders, Q&A
- **Google Drive** — Policy document repository
- **Qontext** — BIU-specific compliance documents
- **SQLite** — Local state management and audit trail

## Setup

### Prerequisites

- Claude Code CLI installed
- Node.js 18+ (for MCP servers via npx)
- SQLite3 CLI
- API credentials for Linear, Slack, Google Drive, and Qontext

### 1. Clone and Navigate

```bash
cd legal-compliance-agent
```

### 2. Configure Environment

Copy the environment template and fill in your credentials:

```bash
cp config/.env.example config/.env
```

Edit `config/.env` with your API keys. See the template for required variables.

### 3. Initialize Database

```bash
./src/core/init-db.sh
```

This creates `data/compliance_agent.db` with the full schema.

### 4. Configure MCP Servers

Copy the MCP configuration example and adjust if needed:

```bash
cp .mcp.json.example .mcp.json
```

The `.mcp.json` file configures all MCP servers. Verify that each server can connect:

```bash
# Start Claude Code in this directory — it will pick up .mcp.json automatically
claude
```

Then test connectivity:
- List Linear teams to confirm access
- Post a test message to a Slack channel
- List files in the Google Drive compliance folder

## Project Structure

```
legal-compliance-agent/
├── CLAUDE.md                          # Agent system prompt
├── .mcp.json.example                  # MCP server configuration (copy to .mcp.json)
├── config/
│   └── .env.example                   # Environment variable template
├── data/
│   └── compliance_agent.db            # SQLite database (created by init)
└── src/
    ├── core/
    │   ├── schema.sql                 # Database schema
    │   ├── init-db.sh                 # Database initialization script
    │   └── compliance-frameworks.md   # Reference: required policies checklist
    ├── integrations/
    │   ├── linear.md                  # Linear usage guide
    │   ├── slack.md                   # Slack usage guide
    │   ├── gdrive.md                  # Google Drive usage guide
    │   └── qontext.md                # Qontext usage guide
    └── workflows/
        ├── audit-workflow.md          # Full audit workflow definition
        ├── outreach-workflow.md       # Team outreach process
        └── knowledge-base.md         # Compliance Q&A process
```

## Implementation Phases

### Phase 1: Foundation (Current)
- [x] Project structure and MCP configuration
- [x] SQLite database schema with views and indexes
- [x] Core workflow definitions
- [x] Integration guides
- [ ] Test connectivity to all MCP servers
- [ ] Configure Slack channels and Linear team

### Phase 2: Discovery & Inventory
- [ ] Scan Google Drive for all policy documents
- [ ] Scan Qontext for BIU-specific documents
- [ ] Populate policies table
- [ ] Create Linear project with batched tickets

### Phase 3: Gap Analysis & Drafting
- [ ] Run gap analysis against compliance frameworks
- [ ] Draft policies for identified gaps
- [ ] Consistency review across all documents
- [ ] Submit drafts for legal review

### Phase 4: Team Outreach
- [ ] Implement Slack outreach workflow
- [ ] Track responses and incorporate feedback
- [ ] Follow-up reminders for non-responses

### Phase 5: Knowledge Base
- [ ] Deploy compliance Q&A bot
- [ ] Ground responses in approved policies
- [ ] Track questions and surface gaps

## Usage

### Running the Audit

Start Claude Code in this directory and instruct it to begin the audit:

```
Begin the Internal Policy & Procedure Audit. Start with Phase 1: Discovery.
```

The agent will follow the workflow defined in `src/workflows/audit-workflow.md`.

### Asking Compliance Questions

Post questions in the configured Slack channel. The agent responds with policy-grounded answers per `src/workflows/knowledge-base.md`.

### Checking Audit Progress

```sql
-- Run via SQLite MCP or CLI
SELECT * FROM v_audit_progress;
SELECT * FROM v_findings_by_severity;
SELECT * FROM v_outreach_pending;
```

## Open Questions

1. Which Google Drive folder(s) contain compliance documents? (Root folder ID needed)
2. Should we create a dedicated Linear team or use Agentic Ops?
3. Which Slack channels for outreach, legal notifications, and Q&A?
4. Who on the legal team receives final drafts for approval?
5. Which compliance frameworks/standards should gap analysis reference?

## License

MIT License — See LICENSE file for details.
