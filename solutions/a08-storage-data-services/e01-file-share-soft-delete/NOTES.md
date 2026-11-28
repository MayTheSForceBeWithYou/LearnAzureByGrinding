# Notes

**Why it is correct.** Child `fileServices` named `default` with `shareDeleteRetentionPolicy.enabled: true` and `days: 7`. Child share with `shareQuota` and `accessTier: 'TransactionOptimized'`. Account above the marker stays shared-key off.

**Numbers / SKUs.** Retention 7 days (1–365). Quota 1 GiB. `TransactionOptimized` is the GpV2 share default. Templates: <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/fileservices> and <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/fileservices/shares>

**Alternatives.** `Hot` or `Cool` also pass the access-tier test. `Premium` is for FileStorage accounts, not this StorageV2.

**The usual mistake.** Setting blob `deleteRetentionPolicy` instead of `shareDeleteRetentionPolicy`, or putting the share under `blobServices`.
