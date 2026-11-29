# a08-e01-file-share-soft-delete `[WRITE]` (S)

## Goal

Author `fileServices/default` with share soft-delete retention, plus one file share that has a quota and an access tier.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- The compiled template contains `Microsoft.Storage/storageAccounts/fileServices` and `Microsoft.Storage/storageAccounts/fileServices/shares`. The account above the marker stays `StorageV2`, `Standard_LRS`, `lagb` prefix, course tags, HTTPS, TLS 1.2, `allowBlobPublicAccess` false, `allowSharedKeyAccess` false.
- On `fileServices` named `default`, set `shareDeleteRetentionPolicy.enabled` true and `shareDeleteRetentionPolicy.days` (1–365). Template: <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/fileservices>. Soft-delete behaviour: <https://learn.microsoft.com/azure/storage/files/storage-files-prevent-file-share-deletion>.
- On the share, set `shareQuota` (GiB) and `accessTier` (`TransactionOptimized`, `Hot`, `Cool`, or `Premium` as allowed for this account kind). Template: <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/fileservices/shares>.
- Do not add a PSRule suppression.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

Child `fileServices` named `default` with `shareDeleteRetentionPolicy: { enabled: true, days: 7 }`. Child share with `shareQuota` and `accessTier: 'TransactionOptimized'` (or `Hot` / `Cool`).

</details>
