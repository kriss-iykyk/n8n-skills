# Qontext Integration Guide

## Configuration

- **MCP Server**: `@qontext/mcp-server`
- **Required Env**: `QONTEXT_API_KEY`

## Purpose

Qontext provides access to BIU-specific documents and specialized compliance knowledge that may not be in the main Google Drive repository. It serves as a supplementary knowledge source.

## Usage in Audit Workflow

### During Discovery
1. Search Qontext for compliance-related documents
2. Cross-reference with Google Drive findings to avoid duplicates
3. Record unique documents in the `policies` table with `source = 'qontext'`

### During Gap Analysis
1. Search Qontext for regulatory requirements and standards
2. Use as reference material when assessing policy completeness
3. Cross-check BIU-specific requirements against existing policies

### During Drafting
1. Reference Qontext documents for BIU-specific requirements
2. Ensure drafts align with BIU standards and practices
3. Include Qontext references in policy cross-references where applicable

## Common Operations

### Search Documents
Search for compliance-related content by keyword or topic.

### Read Document
Read full document content for analysis and reference.

## Deduplication

When a document appears in both Google Drive and Qontext:
- Prefer the Google Drive version as the primary source (it's the official repository)
- Note the Qontext reference for completeness
- Flag any discrepancies between the two versions as an audit finding with `finding_type = 'inconsistent'`
