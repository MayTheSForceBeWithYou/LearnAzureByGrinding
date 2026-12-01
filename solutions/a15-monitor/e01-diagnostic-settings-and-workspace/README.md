# a15-e01-diagnostic-settings-and-workspace `[WRITE]` (S)

## Goal

Declare a small Log Analytics workspace (`PerGB2018`, 30-day retention) and a diagnostic setting that sends a storage account's blob **logs** and **Transaction** metrics to that workspace.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.OperationalInsights/workspaces` named `lagb-a15e01-logs`. SKU `PerGB2018`. `retentionInDays: 30`. Creating a workspace has no direct charge; you pay for ingestion and retention. Analytics Logs include **31 days** of retention at no extra retention charge, so 30 days stays inside that window. The first **5 GB/month** of Analytics Logs ingestion per billing account is free. Sources: <https://learn.microsoft.com/azure/azure-monitor/logs/log-analytics-workspace-overview> (Cost), <https://learn.microsoft.com/azure/azure-monitor/logs/cost-logs>, <https://learn.microsoft.com/azure/templates/microsoft.operationalinsights/workspaces> (`PerGB2018`, `retentionInDays`).
- One `Microsoft.Storage/storageAccounts` whose name starts with `lagba15e01` (storage names: `lagb` prefix, no hyphen). `sku.name: 'Standard_LRS'`. `kind: 'StorageV2'`. `supportsHttpsTrafficOnly: true`. `minimumTlsVersion: 'TLS1_2'`. `allowBlobPublicAccess: false`. `allowSharedKeyAccess: false`.
- One `Microsoft.Insights/diagnosticSettings` named `diag-a15e01-blob`, **scoped to the account's blob service** (`Microsoft.Storage/storageAccounts/blobServices` named `default`). Resource logs `StorageRead`, `StorageWrite`, and `StorageDelete` live on the blob service, not on the account. Account-level and blob-service **Transaction** metrics are separate namespaces. Sources: <https://learn.microsoft.com/azure/storage/common/monitor-storage>, <https://learn.microsoft.com/azure/storage/blobs/monitor-blob-storage-reference> (resource logs table: those three categories → `StorageBlobLogs`).
- Destination is the workspace (`workspaceId`). Set `logAnalyticsDestinationType: 'Dedicated'` (resource-specific tables). `Dedicated` writes each category to its own table (`StorageBlobLogs` here) instead of the legacy `AzureDiagnostics` table. Sources: <https://learn.microsoft.com/azure/azure-monitor/essentials/diagnostic-settings>, <https://learn.microsoft.com/azure/azure-monitor/essentials/resource-logs> (Collection mode), <https://learn.microsoft.com/azure/templates/microsoft.insights/diagnosticsettings> (`logAnalyticsDestinationType`: `Dedicated` or null).
- Enable blob-service **Transaction** metrics on that same setting (`metrics` category `Transaction`). Platform metrics are collected automatically; a diagnostic setting is how you route them to Logs. Source: <https://learn.microsoft.com/azure/azure-monitor/essentials/diagnostic-settings> (Sources).
- Location from `location`. `tags: tags`. No PSRule suppression.

**Cost class (East US, USD, Retail Prices API, queried 2026-12-01 19:15 UTC).** Meter **Analytics Logs Data Ingestion**, sku Analytics Logs, `armRegionName eq 'eastus'`: **$2.30 / GB** (a $0.00 sibling meter is the free-grant line). Meter **Analytics Logs Data Retention**: **$0.10 / GB-month** after the included period. Official page: [Azure Monitor](https://azure.microsoft.com/pricing/details/monitor/). A typical lab under the 5 GB grant is **$0**. Tear the workspace down when the unit is finished.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

Workspace `Microsoft.OperationalInsights/workspaces@2022-10-01` named `lagb-a15e01-logs`, `sku.name: 'PerGB2018'`, `retentionInDays: 30`. Storage `Microsoft.Storage/storageAccounts@2023-05-01` named `lagba15e01` plus `uniqueString(...)`. Child `blobServices` named `default`. Then `Microsoft.Insights/diagnosticSettings@2021-05-01-preview` named `diag-a15e01-blob` with `scope: blobService`, `workspaceId: logs.id`, `logAnalyticsDestinationType: 'Dedicated'`, logs `StorageRead` / `StorageWrite` / `StorageDelete`, metrics `Transaction`.

</details>
