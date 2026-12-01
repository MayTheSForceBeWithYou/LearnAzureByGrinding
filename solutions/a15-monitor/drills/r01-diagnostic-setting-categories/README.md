# a15-r01-diagnostic-setting-categories `[DRILL]` (XS)

## Skill

On the given blob service, declare a diagnostic setting that sends blob resource logs `StorageRead`, `StorageWrite`, and `StorageDelete` plus **Transaction** metrics to the given workspace (`workspaceName`). Use `logAnalyticsDestinationType: 'Dedicated'` and name `diagnosticSettingName`.

Blob resource logs live on `Microsoft.Storage/storageAccounts/blobServices`, not on the account. `Dedicated` writes those categories to `StorageBlobLogs`. Sources: <https://learn.microsoft.com/azure/storage/blobs/monitor-blob-storage-reference> (resource logs table), <https://learn.microsoft.com/azure/azure-monitor/essentials/diagnostic-settings> (`logAnalyticsDestinationType`).

## Rules

Fresh copy via `scripts/rep.ps1`. You may consult `az --help` and Microsoft Learn. No live Azure. No hints. No lab.

## Target

About 8 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
