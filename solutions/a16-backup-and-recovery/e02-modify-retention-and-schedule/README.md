# a16-e02-modify-retention-and-schedule `[MODIFY]` (S)

## Goal

The starter already has Recovery Services vault `rsv-a16e02-vault` and Standard VM policy `pol-a16e02-vm`. Change the **schedule time** and **daily retention** to the values below. Keep the vault and the rest of the policy.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- Keep `Microsoft.RecoveryServices/vaults` `rsv-a16e02-*` and `backupPolicies` `pol-a16e02-*`.
- Change `scheduleRunTimes[0]` from `2025-01-01T22:00:00Z` to **`2025-01-01T02:00:00Z`**.
- Change `retentionTimes[0]` to the **same** instant `2025-01-01T02:00:00Z`. Schedule and retention times must match.
- Change daily `retentionDuration.count` from `7` to **`30`**. Keep `durationType: 'Days'`.
- Keep `AzureIaasVM`, `policyType: 'V1'`, Daily, `timeZone: 'UTC'`, `instantRpRetentionRangeInDays: 2`. Standard V1 instant restore is 1–5 days (default 2). Source: <https://learn.microsoft.com/azure/backup/backup-azure-vms-automation> (Configuring Instant restore snapshot retention).

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

Both `scheduleRunTimes` and `retentionTimes` arrays should list `'2025-01-01T02:00:00Z'`. Set `retentionDuration.count` to `30`. Leave instant restore at `2`.

</details>
