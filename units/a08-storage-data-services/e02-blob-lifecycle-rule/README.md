# a08-e02-blob-lifecycle-rule `[WRITE]` (M)

## Goal

Enable blob versioning and author a lifecycle management policy that cools, archives, and deletes current blobs under a prefix, and deletes previous versions after N days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- The compiled template contains `Microsoft.Storage/storageAccounts/blobServices` and `Microsoft.Storage/storageAccounts/managementPolicies`. The account above the marker stays `allowSharedKeyAccess` false.
- `blobServices/default` has `isVersioningEnabled: true`.
- `managementPolicies` named `default`. One rule with a `prefixMatch` filter from the `prefixMatch` parameter.
- `actions.baseBlob`: `tierToCool` at **30** days, `tierToArchive` at **90** days, `delete` at **365** days, each using `daysAfterModificationGreaterThan`.
- `actions.version`: `delete` using `daysAfterCreationGreaterThan` from the `versionDeleteDays` parameter.
- Property names are on the template reference: <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/managementpolicies> (`ManagementPolicyRule`, `ManagementPolicyAction`, `DateAfterModification`, `DateAfterCreation`, `prefixMatch`).
- Do not add a PSRule suppression.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

Child `blobServices` named `default` with `isVersioningEnabled: true`. Child `managementPolicies` named `default`. One `Lifecycle` rule, `filters.blobTypes` includes `blockBlob`, `filters.prefixMatch` uses `prefixMatch`. `baseBlob.tierToCool.daysAfterModificationGreaterThan: 30`, archive 90, delete 365. `version.delete.daysAfterCreationGreaterThan: versionDeleteDays`.

</details>
