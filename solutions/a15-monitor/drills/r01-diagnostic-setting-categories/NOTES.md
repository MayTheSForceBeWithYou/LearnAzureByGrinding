# Notes

**Why it is correct.** The setting is scoped to the given blob service, destinations the given workspace, Dedicated mode, three blob log categories plus Transaction metrics.

**Numbers / SKUs.** Workspace `lagb-a15r01-logs` PerGB2018 30-day. Storage `lagba15r01*`. Setting `diag-a15r01-blob`.

**Alternatives.** Account-level settings cannot emit StorageRead/Write/Delete.

**The usual mistake.** Scoping the setting at the storage account instead of `blobServices/default`.
