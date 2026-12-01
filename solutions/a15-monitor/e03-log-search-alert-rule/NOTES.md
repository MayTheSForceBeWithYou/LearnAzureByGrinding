# Notes

**Why it is correct.** Resource-specific blob logs land in `StorageBlobLogs`, not `AzureDiagnostics`. Frequency PT5M and window PT15M, severity 2, still scoped to `lagb-a15e03-logs`.

**Numbers / SKUs.** Workspace `lagb-a15e03-logs` PerGB2018 30-day. Rule `alert-a15e03-blob` `kind: LogAlert` API `2023-12-01`. Query `StorageBlobLogs | where Category == "StorageRead"`.

**Alternatives.** A metric alert (e02) does not need KQL. AzureDiagnostics plus a Category filter is the unsupported pattern Learn calls out for current log-search alerts.

**The usual mistake.** Leaving `AzureDiagnostics` as the table, or shrinking the window below the frequency.
