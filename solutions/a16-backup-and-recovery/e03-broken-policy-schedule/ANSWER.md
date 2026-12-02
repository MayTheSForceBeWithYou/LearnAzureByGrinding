# a16-e03-broken-policy-schedule

## What was wrong
Policy `pol-a16e03-vm` is AzureIaasVM **V1** (Standard) Daily, but `instantRpRetentionRangeInDays` was **7**. Standard V1 instant restore snapshot retention is **1–5** days (default **2**; weekly is fixed at 5).

## Mechanism
The compiled Bicep is valid, so the defect only shows up against Learn's documented range, not at compile time. Learn documents the Standard (V1) instant restore snapshot retention as 1 to 5 days, and 7 is outside it. (The same page's PowerShell sample sets `SnapshotRetentionInDays=7`, which contradicts its own text for a Standard policy; follow the stated range. This course does not deploy, so what the service does with 7 at deploy time is not shown here.) Source: <https://learn.microsoft.com/azure/backup/backup-azure-vms-automation> (Configuring Instant restore snapshot retention). The fix is an integer in 1–5; this solution uses **2** (the documented default). Vault, Daily 02:00 UTC, and 30-day retention stay.

## Which tool showed it
Pester `sets Standard V1 instant restore snapshot retention to 1-5 days`. No `Azure.Pillar.Security.L1` rule fires on this value (`Azure.RSV.StorageType` / `Azure.RSV.ReplicationAlert` are Reliability, not L1; `Azure.RSV.Immutable` is Security without a maturity L1 label).
