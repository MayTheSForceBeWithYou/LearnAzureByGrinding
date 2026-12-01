# a16-e03-broken-policy-schedule `[BUG]` (S)

## Goal

Standard V1 instant restore snapshot retention on `pol-a16e03-vm` is set to a value Learn documents as invalid. Find and fix it. Write `ANSWER.md`.

## Constraints

- The starter compiles. The advertised defect is `instantRpRetentionRangeInDays: 7` on an AzureIaasVM **V1** (Standard) Daily policy. Learn's PowerShell sample assigns `SnapshotRetentionInDays=7`, but the same page states the Standard range is **1–5** (default **2**; weekly is fixed at 5). Source: <https://learn.microsoft.com/azure/backup/backup-azure-vms-automation> (Configuring Instant restore snapshot retention: "The default value will be 2. You can set the value with a minimum of 1 and maximum of 5. For weekly backup policies, the period is set to 5 and can't be changed.").
- Keep the vault `rsv-a16e03-vault`, the policy name, Daily `2025-01-01T02:00:00Z`, and 30-day retention. Set instant restore to an integer in **1–5**.
- No `Azure.Pillar.Security.L1` rule fires on this value. `Azure.RSV.StorageType` / `Azure.RSV.ReplicationAlert` are Reliability, not L1. Pester grades the range. Do not put a rule id in `ExpectDiagnostics`.

Required `ANSWER.md` headings (exact lines):

- `## What was wrong`
- `## Mechanism`
- `## Which tool showed it`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
