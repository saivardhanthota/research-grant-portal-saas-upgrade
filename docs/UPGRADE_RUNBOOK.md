# Research Grant Portal — v1.0 to v2.0 Upgrade Cutover Runbook

## 1. Change Overview
* **Application:** Multi-Tier Research Grant Portal (IIS + ASP.NET Core + SQL Server)
* **Release Path:** `v1.0.0` → `v2.0.0` (Adds Compliance Review workflow & API v2 endpoints)
* **Maintenance Window:** Saturday 18:00–20:00 PT (Estimated downtime: 20 minutes)

## 2. Pre-Upgrade Preparation (T-30 Minutes)
- [ ] Verify full SQL Server backup of `ResearchGrantDB`:
  ```sql
  BACKUP DATABASE ResearchGrantDB
  TO DISK = 'C:\Backups\ResearchGrantDB_v1_PreUpgrade.bak'
  WITH INIT, COMPRESSION, CHECKSUM;
  ```
- [ ] Export current IIS `web.config` and document `ResearchGrantAppPool` identity, .NET CLR version, and site bindings.
- [ ] Confirm Git release tag `v2.0.0` is built and artifact hash is verified in Visual Studio.
- [ ] Notify stakeholders that maintenance window is starting.

## 3. Cutover Execution (T-0)
1. **Stop IIS Application Pool:** Run `Stop-WebAppPool -Name "ResearchGrantAppPool"` in PowerShell.
2. **Execute Database Migration:** Run `sql/v1_to_v2_migration_and_rollback.sql` against `ResearchGrantDB` in SSMS.
3. **Deploy Application Binaries:** Copy v2.0 build output and updated `web.config` to `C:\inetpub\wwwroot\ResearchGrantPortal`.
4. **Start IIS Application Pool:** Run `Start-WebAppPool -Name "ResearchGrantAppPool"`.

## 4. Post-Upgrade Validation (Smoke Test & UAT)
- [ ] Call `GET /health` and confirm HTTP `200 OK` with `"version": "2.0.0"`.
- [ ] Call `GET /api/v2/grants` and verify JSON payload includes `complianceStatus`.
- [ ] Submit test compliance review via `POST /api/v2/compliance` and verify row persists in `dbo.ComplianceReviews`.
- [ ] Check IIS W3C logs (`C:\inetpub\logs\LogFiles\W3SVC1`), custom stdout logs, and Windows Event Viewer for any `HTTP 500/503`.
- [ ] Run post-upgrade SQL reconciliation query and confirm zero missing or orphaned records.

## 5. Rollback Criteria & Procedure
* **Trigger:** Failed SQL migration, P1 functional defect during UAT, or sustained `HTTP 500/503` errors > 5 minutes.
* **Steps:** Stop `ResearchGrantAppPool` → Run rollback block in `v1_to_v2_migration_and_rollback.sql` (or restore `.bak`) → Restore v1.0 binaries and `web.config` → Restart App Pool → Re-verify v1.0 smoke test.
