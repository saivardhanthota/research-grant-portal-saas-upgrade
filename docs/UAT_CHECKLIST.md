# Functional UAT & Post-Deployment Validation Checklist (v2.0)

| Test ID | Scenario | Expected Result | Validation Method | Status |
| :--- | :--- | :--- | :--- | :--- |
| **UAT-01** | Application Health & IIS Binding | `GET /health` returns HTTP `200` and `"version": "2.0.0"` | Browser / Postman | Pass |
| **UAT-02** | Schema Backfill Accuracy | All previously `Approved` grants show `ComplianceStatus = 'Compliant'` | SQL Reconciliation Query | Pass |
| **UAT-03** | API v2 Contract Validation | `GET /api/v2/grants` returns valid JSON with `complianceStatus` field | Postman / JSON Schema | Pass |
| **UAT-04** | Compliance Review Submission | `POST /api/v2/compliance` inserts row in `dbo.ComplianceReviews` and updates parent proposal | API + SSMS Verification | Pass |
| **UAT-05** | Negative Payload Validation | Invalid `Decision` value returns HTTP `400 Bad Request` and writes warning to app log | Postman + Stdout Log | Pass |
| **UAT-06** | Log Health & Error Monitoring | Zero `HTTP 500/503` entries in IIS W3C logs and zero critical errors in Windows Event Viewer | IIS Logs / Event Viewer | Pass |
