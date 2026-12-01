# a15-e03-log-search-alert-rule `[MODIFY]` (S)

## Goal

The starter already has a scheduled query (log search) alert rule. Read the KQL, then change the **query table**, **evaluation frequency**, **window size**, and **severity** to match the constraints.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- Keep workspace `lagb-a15e03-logs` (`PerGB2018`, 30-day) and rule `alert-a15e03-blob` (`kind: 'LogAlert'`). Do not drop `scopes` on that workspace.
- **Read the shipped query.** It is `AzureDiagnostics | where Category == "StorageRead"`. Blob Storage resource logs in resource-specific mode land in **`StorageBlobLogs`**, not `AzureDiagnostics`. A one-minute (and generally current) log-search alert that filters `AzureDiagnostics` on a `Category` with an equivalent resource-specific table is the unsupported pattern; query the resource-specific table directly. Sources: <https://learn.microsoft.com/azure/storage/blobs/monitor-blob-storage-reference> (Resource logs: `StorageRead` / `StorageWrite` / `StorageDelete` → table `StorageBlobLogs`), <https://learn.microsoft.com/azure/azure-monitor/alerts/alerts-log> (Frequency of evaluation: "The query uses the `AzureDiagnostics` table and filters on a `Category` value that has an equivalent resource-specific table … Query the resource-specific table directly instead"), <https://learn.microsoft.com/azure/azure-monitor/essentials/resource-logs> (resource-specific vs Azure diagnostics mode).
- Change the query so it uses table **`StorageBlobLogs`** and still filters `Category == "StorageRead"`. Do not keep `AzureDiagnostics` as the queried table.
- `evaluationFrequency: 'PT5M'`. `windowSize: 'PT15M'`. Frequency is how often the query runs (one minute to one day); window size is the aggregation granularity. Source: <https://learn.microsoft.com/azure/azure-monitor/alerts/alerts-log> (Measurement / Alert logic) and <https://learn.microsoft.com/azure/templates/microsoft.insights/scheduledqueryrules> (`2023-12-01` is a listed GA version; `evaluationFrequency`, `windowSize`).
- `severity: 2` (Sev 2). Source: same scheduledQueryRules page (`severity`).
- Location from `location` (log search rules are regional, unlike metric alerts). `tags: tags`. No PSRule suppression.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

On `alert-a15e03-blob`, set `severity: 2`, `evaluationFrequency: 'PT5M'`, `windowSize: 'PT15M'`, and `criteria.allOf[0].query` to `StorageBlobLogs | where Category == "StorageRead"`.

</details>
