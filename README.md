# Multi-Tier Research Grant Portal & SaaS Upgrade Simulation (v1.0 → v2.0)

An end-to-end simulation of an enterprise multi-tier web application upgrade hosted on **Windows Server / IIS** with a **SQL Server** backend. Designed to mirror Higher Education & Research SaaS technical consulting delivery—covering environment preparation, transactional SQL schema migrations, JSON/XML payload validation, IIS/Event/SMTP log diagnostics, and rollback execution.

---

## Architecture Overview

```text
[ Browser / Client (HTML, CSS, JS) ]
                 |
                 v  (HTTP/HTTPS - JSON / XML)
[ Windows Server + IIS (web.config / App Pool) ]
                 |
                 v
[ ASP.NET Core Application Tier (C# / OOP) ] ---> [ SMTP Notification Service ]
                 |
                 v  (T-SQL / Stored Procedures)
[ Microsoft SQL Server (ResearchGrantDB) ]
```

## Upgrade Scope: v1.0 → v2.0

| Component | v1.0 (Baseline) | v2.0 (Upgraded Release) |
| :--- | :--- | :--- |
| **Database Schema** | `dbo.GrantProposals` baseline table | Added `ComplianceStatus` column, `dbo.ComplianceReviews` table, and validation stored procedure |
| **API Contract** | `GET/POST /api/v1/grants` | Added `/api/v2/grants` and `/api/v2/compliance` endpoints with JSON/XML validation |
| **Hosting & Config** | IIS App Pool (`ResearchGrantAppPool`) | Updated `web.config` logging & environment variables with documented config baseline |
| **Release Governance** | Manual deployment | Formal Cutover Runbook, UAT Checklist, and tested SQL Rollback script |

## Repository Structure

```text
research-grant-portal-saas-upgrade/
├── README.md
├── .gitignore
├── sql/
│   ├── v1_initial_schema.sql
│   └── v1_to_v2_migration_and_rollback.sql
├── src/
│   └── ResearchGrantPortal/
│       ├── Program.cs
│       ├── web.config
│       └── Models/
│           └── GrantProposal.cs
└── docs/
    ├── UPGRADE_RUNBOOK.md
    ├── UAT_CHECKLIST.md
    └── RCA_INCIDENT_REPORTS.md
```

## Tech Stack
* **Backend & OOP:** C# (ASP.NET Core), REST APIs, JSON, XML
* **Database:** Microsoft SQL Server (T-SQL, Transactional Migrations, Stored Procedures)
* **Server & Hosting:** Windows Server, Internet Information Services (IIS), Visual Studio
* **Diagnostics & Governance:** IIS W3C Logs, Windows Event Viewer, SMTP Logs, Git, Cutover Runbooks, RCA Documentation

## Key Consulting Deliverables
1. **Upgrade Cutover Runbook (`docs/UPGRADE_RUNBOOK.md`):** Step-by-step pre-upgrade backup, IIS App Pool drain, SQL migration, smoke testing, and rollback trigger procedures.
2. **Root Cause Analysis Reports (`docs/RCA_INCIDENT_REPORTS.md`):** Fault-injection troubleshooting covering `HTTP 500.19` IIS configuration errors, SQL Server deadlocks/timeouts, and SMTP relay failures.
3. **Functional UAT Checklist (`docs/UAT_CHECKLIST.md`):** Post-upgrade verification matrix for API responses, database integrity, and log health.

## Author
**Sai Vardhan Thota** — SaaS Technical Consulting Analyst  
[GitHub](https://github.com/saivardhanthota)
