# Root Cause Analysis (RCA) Lab Reports

Fault-injection scenarios executed during the v1.0 → v2.0 upgrade simulation to validate log diagnostics and incident resolution workflows.

## Incident 1: HTTP 500.19 Internal Server Error After IIS Cutover
* **Symptom:** Portal returned `HTTP 500.19 (0x8007000d)` immediately after deploying v2.0 `web.config`.
* **Diagnostic Sources:** IIS W3C Logs (`sc-status=500`, `sc-substatus=19`), Windows Event Viewer (Application Log).
* **Root Cause:** Malformed XML closing tag in `<environmentVariables>` inside `web.config` prevented IIS from parsing the configuration file.
* **Resolution:** Validated `web.config` XML syntax against the staging baseline, redeployed the corrected file, and recycled `ResearchGrantAppPool`.
* **Preventive Action:** Added automated XML validation to the pre-upgrade checklist in `UPGRADE_RUNBOOK.md`.

## Incident 2: SQL Server Connection Timeout During Post-Upgrade Smoke Test
* **Symptom:** `POST /api/v2/compliance` failed with HTTP `500` after 30 seconds.
* **Diagnostic Sources:** Custom ASP.NET Core stdout log (`SqlException: Execution Timeout Expired`), SQL Server `sys.dm_exec_requests`.
* **Root Cause:** An uncommitted manual test transaction in SSMS held an exclusive table lock on `dbo.GrantProposals`, blocking API writes.
* **Resolution:** Identified the blocking SPID using `sp_who2`, rolled back the orphaned session, and confirmed immediate API recovery.
* **Preventive Action:** Enforced explicit `BEGIN TRY / CATCH` transactional blocks and session checks prior to reopening IIS traffic.

## Incident 3: Missing Compliance Approval Email Notifications
* **Symptom:** Compliance reviews saved to SQL Server, but faculty did not receive confirmation emails.
* **Diagnostic Sources:** Local SMTP relay log (MailHog/PaperCut) and custom application logs.
* **Root Cause:** Production `appsettings` referenced legacy SMTP port `25` without TLS credentials required by the upgraded relay configuration.
* **Resolution:** Updated SMTP configuration to port `587` with TLS enabled, verified handshake in SMTP protocol logs, and confirmed email delivery.
* **Preventive Action:** Added an end-to-end email notification smoke test to `UAT_CHECKLIST.md`.
