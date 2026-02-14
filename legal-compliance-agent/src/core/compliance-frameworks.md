# Compliance Frameworks Reference

This document lists the policies and procedures typically required for a fintech company operating in the EU. Use this as the checklist for gap analysis.

## Required Policies (Fintech / EU)

### Data Protection & Privacy
| Policy | Regulatory Basis | Priority |
|--------|-----------------|----------|
| Data Protection Policy | GDPR Art. 24 | Critical |
| Privacy Notice (Customers) | GDPR Art. 13-14 | Critical |
| Privacy Notice (Employees) | GDPR Art. 13-14 | Critical |
| Data Retention & Deletion Policy | GDPR Art. 5(1)(e), 17 | Critical |
| Data Breach Response Procedure | GDPR Art. 33-34 | Critical |
| Data Processing Agreement Template | GDPR Art. 28 | High |
| Data Subject Rights Procedure | GDPR Art. 15-22 | High |
| Data Protection Impact Assessment Procedure | GDPR Art. 35 | High |
| Cross-Border Data Transfer Policy | GDPR Art. 44-49 | High |
| Cookie Policy | ePrivacy Directive | Medium |

### Information Security
| Policy | Regulatory Basis | Priority |
|--------|-----------------|----------|
| Information Security Policy | ISO 27001, BaFin MaRisk | Critical |
| Access Control Policy | ISO 27001 A.9 | Critical |
| Incident Response Plan | ISO 27001 A.16 | Critical |
| Acceptable Use Policy | ISO 27001 A.8 | High |
| Password / Authentication Policy | ISO 27001 A.9 | High |
| Encryption Policy | ISO 27001 A.10 | High |
| Network Security Policy | ISO 27001 A.13 | High |
| Mobile Device & Remote Work Policy | ISO 27001 A.6.2 | Medium |
| Physical Security Policy | ISO 27001 A.11 | Medium |

### Financial Compliance
| Policy | Regulatory Basis | Priority |
|--------|-----------------|----------|
| AML/KYC Policy | EU AMLD, GwG | Critical |
| Sanctions Screening Procedure | EU Sanctions Regulations | Critical |
| Suspicious Activity Reporting Procedure | GwG § 43 | Critical |
| Customer Due Diligence Procedure | EU AMLD Art. 13 | Critical |
| Transaction Monitoring Procedure | EU AMLD | High |
| Politically Exposed Persons (PEP) Procedure | EU AMLD Art. 20-23 | High |
| Regulatory Reporting Procedure | Various | High |

### Employment & HR
| Policy | Regulatory Basis | Priority |
|--------|-----------------|----------|
| Code of Conduct | Corporate governance best practice | High |
| Whistleblowing Policy | EU Whistleblower Directive | Critical |
| Anti-Bribery & Corruption Policy | UK Bribery Act, local law | High |
| Conflict of Interest Policy | Corporate governance | High |
| Equal Opportunity & Anti-Discrimination Policy | AGG (Germany) | High |
| Employee Onboarding/Offboarding Procedure | InfoSec, Data Protection | Medium |

### Business Continuity
| Policy | Regulatory Basis | Priority |
|--------|-----------------|----------|
| Business Continuity Plan | BaFin MaRisk, ISO 22301 | Critical |
| Disaster Recovery Plan | BaFin MaRisk | Critical |
| Crisis Communication Plan | Best practice | High |
| Backup & Recovery Procedure | ISO 27001 A.12 | High |

### Vendor & Third-Party Management
| Policy | Regulatory Basis | Priority |
|--------|-----------------|----------|
| Vendor Risk Management Policy | BaFin MaRisk AT 9 | High |
| Outsourcing Policy | EBA Outsourcing Guidelines | Critical |
| Third-Party Due Diligence Procedure | Various | High |
| SLA Management Procedure | Operational best practice | Medium |

### Corporate Governance
| Policy | Regulatory Basis | Priority |
|--------|-----------------|----------|
| Corporate Governance Framework | Company law, BaFin | High |
| Board & Committee Charters | Company law | Medium |
| Delegation of Authority Matrix | Internal control | High |
| Related Party Transaction Policy | Company law | Medium |

### Operational Risk
| Policy | Regulatory Basis | Priority |
|--------|-----------------|----------|
| Operational Risk Management Policy | BaFin MaRisk | High |
| Change Management Procedure | ITIL, ISO 27001 | High |
| Incident Management Procedure | ISO 27001 A.16 | High |
| Risk Assessment Procedure | ISO 31000 | High |
| Internal Audit Charter | IIA Standards | Medium |
| Record Retention Policy | Various regulations | High |

## Gap Analysis Approach

For each policy in this checklist:

1. **Search** the policies database for a match (by title, topic, or keywords)
2. **Assess** if a match exists:
   - **Found & Current**: Mark as compliant, verify completeness
   - **Found & Outdated**: Create finding with `finding_type = 'outdated'`
   - **Not Found**: Create finding with `finding_type = 'missing'`
   - **Found & Incomplete**: Create finding with `finding_type = 'incomplete'`
3. **Prioritize** based on the priority column (Critical → High → Medium → Low)
4. **Document** the regulatory basis in the finding description

## Notes

- This checklist is a starting point. Specific regulatory requirements may vary based on:
  - Jurisdictions where finmid operates
  - Specific licenses held
  - Products and services offered
  - Size and complexity of operations
- The legal team should validate this checklist against their understanding of applicable requirements
- Some policies may be combined (e.g., a single "Information Security Policy" covering multiple ISO 27001 controls)
