# Notes

**Why it is correct.** Workspace `PerGB2018` with 30-day retention stays inside the included Analytics Logs retention window. The diagnostic setting is scoped to the blob service because `StorageRead` / `StorageWrite` / `StorageDelete` are blob-service categories; `Dedicated` writes them to `StorageBlobLogs`. Transaction metrics are routed on the same setting.

**Numbers / SKUs.** Workspace `lagb-a15e01-logs`, storage `lagba15e01*` Standard_LRS StorageV2, setting `diag-a15e01-blob`. Retention 30. Analytics Logs ingestion **$2.30/GB** after the first 5 GB/month (Retail 2026-12-01 19:18:50 UTC).

**Alternatives.** Account-level diagnostic settings cannot emit those three blob log categories. AzureDiagnostics mode (`logAnalyticsDestinationType` omitted) is the legacy table; this exercise grades resource-specific.

**The usual mistake.** Scoping the setting at the storage account, or querying `AzureDiagnostics` later (e03).
