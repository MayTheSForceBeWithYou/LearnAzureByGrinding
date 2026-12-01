# a15-e04-broken-alert-scope

## What was wrong
Metric alert `alert-a15e04-tx` evaluates storage metric `Transactions` (`Microsoft.Storage/storageAccounts`) but its `scopes` array pointed at workspace `lagb-a15e04-logs` instead of the storage account.

## Mechanism
A metric alert's target is the resource id list in `scopes`. Platform metric `Transactions` with namespace `Microsoft.Storage/storageAccounts` is collected on the storage account, not on a Log Analytics workspace. Pointing `scopes` at the workspace means the rule is watching the wrong resource type. Sources: <https://learn.microsoft.com/azure/templates/microsoft.insights/metricalerts> (`scopes`), <https://learn.microsoft.com/azure/azure-monitor/alerts/alerts-metric> (Configure the scope), <https://learn.microsoft.com/azure/storage/blobs/monitor-blob-storage-reference> (`Transactions` on `Microsoft.Storage/storageAccounts`).

## Which tool showed it
Pester `scopes the Transactions metric alert to the storage account, not the workspace`. The starter compiled and was Security L1 clean; no PSRule L1 rule fires on a wrong metric-alert scope offline. Pester is the detector (same idea as A12 e04).
