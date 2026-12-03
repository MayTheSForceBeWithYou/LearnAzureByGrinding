# Notes

**Why it is correct.** Resource-specific blob logs land in `StorageBlobLogs`, not `AzureDiagnostics`. Frequency PT5M and window PT15M, severity 2, still scoped to `lagb-a15e03-logs`.

**Numbers / SKUs.** Workspace `lagb-a15e03-logs` PerGB2018 30-day. Rule `alert-a15e03-blob` `kind: LogAlert` API `2023-12-01`. Query `StorageBlobLogs | where Category == "StorageRead"`.

**Alternatives.** A metric alert (e02) does not need KQL. Learn's `alerts-log` page lists an `AzureDiagnostics` query that filters on a `Category` with a resource-specific equivalent as unsupported **only for one-minute-frequency** log-search rules. The starter's `PT1H` rule is not one of those, and this solution's `PT5M` is not either. The reason to query `StorageBlobLogs` here is that e01 sends the blob categories to resource-specific tables (`Dedicated`), so `AzureDiagnostics` would not contain these rows.

**The usual mistake.** Leaving `AzureDiagnostics` as the table, or shrinking the window below the frequency.
