# a15-e04-broken-alert-scope `[BUG]` (S)

## Goal

Metric alert `alert-a15e04-tx` watches storage metric `Transactions` but its **scope** is the Log Analytics workspace, not the storage account. Point `scopes` at the storage account, keep the workspace and the account, and explain the defect in `ANSWER.md`.

> **This starter is supposed to fail its tests, on purpose.** This is a `[BUG]`. The template already has the workspace, the storage account, and the metric alert; they compile. The alert's `scopes` array is the workspace, so the storage metric is evaluated on the wrong resource. Tests fail until `scopes` is the storage account. Nothing to uncomment or delete.

## Constraints

- Keep workspace `lagb-a15e04-logs`, storage whose name starts with `lagba15e04`, and metric alert `alert-a15e04-tx`.
- `scopes` must be the storage account resource id. A metric alert's target is the resource (or list of resources) in `scopes`. `Transactions` is a `Microsoft.Storage/storageAccounts` platform metric (blob-service `Transactions` is a different namespace). A Log Analytics workspace is not that resource type. Sources: <https://learn.microsoft.com/azure/templates/microsoft.insights/metricalerts> (`scopes`: "The list of resource id's that this metric alert is scoped to"), <https://learn.microsoft.com/azure/azure-monitor/alerts/alerts-metric> (Configure the scope), <https://learn.microsoft.com/azure/storage/blobs/monitor-blob-storage-reference> (`Transactions` on `Microsoft.Storage/storageAccounts`).
- Keep `evaluationFrequency: 'PT5M'` and `windowSize: 'PT15M'` (window larger than frequency). Keep metric `Transactions`, Total, GreaterThan 10, severity 3.
- Graded in Pester. No `Azure.Pillar.Security.L1` rule fires on this scope mismatch offline, so Pester is the detector (same idea as A12 e04). Do not add a PSRule suppression.
- `ANSWER.md` uses the headings below.

Required `ANSWER.md` headings (exact lines):

- `## What was wrong`
- `## Mechanism`
- `## Which tool showed it`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
