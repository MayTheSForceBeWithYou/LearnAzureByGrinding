# Notes

**Why it is correct.** `blobServices/default` has versioning on. `managementPolicies` named `default` with one Lifecycle rule: `prefixMatch` from the parameter, `baseBlob` cool 30 / archive 90 / delete 365 (`daysAfterModificationGreaterThan`), `version.delete` with `daysAfterCreationGreaterThan` from `versionDeleteDays`.

**Numbers / SKUs.** Account stays `Standard_LRS` / Hot. Version delete default 14 days. Property names: <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/managementpolicies>

**Alternatives.** Extra snapshot actions would compile; this exercise grades base blobs plus versions.

**The usual mistake.** Using `daysAfterCreationGreaterThan` on `baseBlob` (the course rule uses modification age for current blobs) or putting `versionDeleteDays` on `baseBlob.delete`.
