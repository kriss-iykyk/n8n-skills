# Google Drive Integration Guide

## Configuration

- **MCP Server**: `@anthropic/gdrive-mcp-server`
- **Required Env**: `GOOGLE_CREDENTIALS`

## Folder Structure

The compliance documents should be organized in Google Drive. Expected structure:

```
Compliance Documents/
├── Policies/                 # Approved, current policies
│   ├── Data Protection/
│   ├── Information Security/
│   ├── Financial Compliance/
│   ├── Employment/
│   ├── Business Continuity/
│   ├── Vendor Management/
│   ├── Corporate Governance/
│   └── Operational Risk/
├── Procedures/               # Operational procedures linked to policies
├── Templates/                # Policy and procedure templates
├── Drafts/                   # Work-in-progress documents
│   └── Agent Drafts/        # Drafts created by this agent
├── Archive/                  # Superseded or retired documents
└── Reference/                # External regulations, standards, guides
```

The root folder ID must be configured during setup. The agent should be able to navigate this hierarchy.

## Discovery Process

### Step 1: List Root Folder
List all files and folders in the compliance root folder.

### Step 2: Recursive Scan
For each subfolder, list contents and record:
- File name
- File ID
- MIME type (filter for documents: Google Docs, PDFs, Word)
- Last modified timestamp
- Parent folder path (for topic classification)

### Step 3: Read Document Content
For each document:
- Read the content via the MCP server
- Extract metadata if available (version, owner, review date)
- Assess document type (policy vs. procedure vs. template)

### Step 4: Record in Database
Insert each document into the `policies` table with:
- `source = 'google_drive'`
- `source_file_id` = Google Drive file ID
- `source_url` = Google Drive URL
- `topic` inferred from folder path
- `last_modified_at` from Drive metadata

## Document Type Detection

Classify documents based on content and naming:
- **Policy**: Contains "Policy" in title, has purpose/scope/enforcement sections
- **Procedure**: Contains "Procedure" or "SOP" in title, has step-by-step instructions
- **Template**: In Templates folder, contains placeholder text
- **Reference**: In Reference folder, external documents

## Saving Drafts

When the agent creates draft policies:
1. Save to the `Drafts/Agent Drafts/` folder
2. Name format: `[DRAFT] [Topic] - [Policy Title] - v[X.X]`
3. Include a header noting: "This is an AI-generated draft for legal review. Not an approved policy."
4. Record the Drive file ID in the `draft_versions` table

## Common Operations

### List Files
List files in a specific folder. Use for discovery scanning.

### Read File
Read document content. Use for:
- Policy content analysis during gap assessment
- Style reference when drafting new policies
- Consistency checking across documents

### Search Files
Search for files by name or content. Use to:
- Find specific policies by keyword
- Locate related documents
- Check for duplicates
