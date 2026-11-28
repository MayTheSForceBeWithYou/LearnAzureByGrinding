# a08-r02-lifecycle-delete-rule `[DRILL]` (S)

## Skill

Author a lifecycle rule that **deletes** blobs under a prefix after N days. This is a slice of A08 e02 (delete only, no cool/archive).

## Rules

Fresh copy via `scripts/rep.ps1`. No live Azure. No hints. `managementPolicies` named `default`. One rule with `prefixMatch` from the `prefixMatch` parameter and `baseBlob.delete.daysAfterModificationGreaterThan` from `deleteAfterDays`. Template: <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/managementpolicies>. Keep `allowSharedKeyAccess: false`.

## Target

About 10 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
