# Slack Integration Guide

## Configuration

- **MCP Server**: `@anthropic/slack-mcp-server`
- **Required Env**: `SLACK_BOT_TOKEN`

## Channel Setup

Configure these channels (exact channel names/IDs to be determined during setup):

| Purpose | Channel | Description |
|---------|---------|-------------|
| Legal team notifications | `#legal-compliance` | Final drafts, sign-off requests |
| Team outreach | Various team channels | Targeted questions to specific teams |
| Compliance Q&A | `#compliance-help` | Open channel for staff compliance questions |
| Agent status | `#compliance-agent-log` | Agent activity log (optional) |

## Message Patterns

### Outreach Message
See `src/workflows/outreach-workflow.md` for full outreach flow.

### Knowledge Base Response
See `src/workflows/knowledge-base.md` for Q&A flow.

### Audit Status Update

For periodic status updates to the legal team:

```
📋 **Compliance Audit Status Update**

**Progress:**
- Policies discovered: [X]
- Gaps identified: [X]
- Drafts in progress: [X]
- Drafts pending review: [X]
- Approved: [X]

**This period:**
- [Summary of key actions taken]
- [Notable findings or completions]

**Next steps:**
- [Planned actions]

Linear project: [link]
```

### Draft Ready for Review

```
📝 **Policy Draft Ready for Review**

**Policy:** [Title]
**Topic:** [Topic]
**Severity:** [Of the gap this addresses]

A draft has been prepared addressing [brief description of gap].

**Key points:**
- [Summary point 1]
- [Summary point 2]

**Linear ticket:** [link]
**Draft location:** [Google Drive link]

Please review and provide feedback or approval.
```

## Common Operations

### Post Message
Send messages to channels or DMs. Always include:
- Clear context for why the message is being sent
- Linear ticket link where applicable
- Specific ask or action item

### Read Messages
Monitor channels for:
- Responses to outreach messages
- New compliance questions in the Q&A channel
- Feedback on drafts

### Thread Replies
Reply in threads to keep conversations organized:
- Follow up on outreach in the original thread
- Answer Q&A questions as thread replies

## Rate Limiting

- Space out messages to avoid notification fatigue
- Batch non-urgent updates into a single status message
- Never send more than one reminder per outreach item
