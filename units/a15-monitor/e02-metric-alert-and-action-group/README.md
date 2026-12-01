# a15-e02-metric-alert-and-action-group `[WRITE]` (S)

## Goal

Declare an action group with an email receiver on the reserved `example.com` domain, and a metric alert rule on a cheap storage account that fires that action group.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.Storage/storageAccounts` whose name starts with `lagba15e02` (no hyphen). `Standard_LRS`, `StorageV2`, HTTPS-only, TLS 1.2, `allowBlobPublicAccess: false`, `allowSharedKeyAccess: false`.
- One `Microsoft.Insights/actionGroups` named `ag-a15e02-email`. `location: 'global'`. `properties.enabled: true`. `groupShortName` at most **12** characters. One `emailReceivers` entry named `ops-email` whose `emailAddress` is `a15-alerts@example.com` (`example.com` is the reserved documentation domain; do not use a real mailbox). `useCommonAlertSchema: true`. Source: <https://learn.microsoft.com/azure/azure-monitor/alerts/action-groups> (email receiver; ARM sample `groupShortName` description: "maximum 12 characters"). A02 already used an action group for the budget; this one is the Monitor alert path.
- One `Microsoft.Insights/metricAlerts` named `alert-a15e02-tx`. `location: 'global'`. `properties.enabled: true`. `severity: 3`. `evaluationFrequency: 'PT5M'`. `windowSize: 'PT15M'`. `scopes` is the storage account. Criteria: static threshold, metric `Transactions`, `metricNamespace: 'Microsoft.Storage/storageAccounts'`, `timeAggregation: 'Total'`, `operator: 'GreaterThan'`, `threshold: 10`. `odata.type` is `Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria` (or the multiple-resource equivalent). Actions include that action group. Sources: <https://learn.microsoft.com/azure/azure-monitor/alerts/alerts-metric> (When to evaluate: Check every / Lookback period), <https://learn.microsoft.com/azure/azure-monitor/alerts/resource-manager-alerts-metric> (`windowSize` ISO 8601 allowed values include `PT5M` and `PT15M`; `evaluationFrequency` includes `PT5M`), <https://learn.microsoft.com/azure/templates/microsoft.insights/metricalerts> (`2018-03-01` is a listed version; Learn's Bicep sample uses it), <https://learn.microsoft.com/azure/storage/blobs/monitor-blob-storage-reference> (`Transactions`, aggregation Total, time grain `PT1M`).
- Lookback (`windowSize`) is **PT15M** and check-every (`evaluationFrequency`) is **PT5M**, so the window is larger than the frequency. Aggregation granularity larger than frequency reduces missed first evaluations on new time series. Source: <https://learn.microsoft.com/azure/azure-monitor/alerts/alerts-troubleshoot-metric> (missing first evaluation period).
- Location from `location` for the storage account. Action group and metric alert stay `global`. `tags: tags`. No PSRule suppression.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

Storage `lagba15e02` plus `uniqueString(...)`. Action group `Microsoft.Insights/actionGroups@2023-01-01` named `ag-a15e02-email`, `location: 'global'`, `groupShortName: 'a15e02ag'`, email `a15-alerts@example.com`. Metric alert `Microsoft.Insights/metricAlerts@2018-03-01` named `alert-a15e02-tx`, `scopes: [storage.id]`, `evaluationFrequency: 'PT5M'`, `windowSize: 'PT15M'`, `severity: 3`, criteria metric `Transactions` / Total / GreaterThan / 10, `actions: [{ actionGroupId: ag.id }]`.

</details>
