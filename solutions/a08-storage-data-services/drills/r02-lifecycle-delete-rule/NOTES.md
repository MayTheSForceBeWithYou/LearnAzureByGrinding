# Notes

**Why it is correct.** `managementPolicies` named `default`. One Lifecycle rule: `prefixMatch` from the parameter, `baseBlob.delete.daysAfterModificationGreaterThan` from `deleteAfterDays`. Shared key stays false.

**Numbers / SKUs.** Default prefix `scratch/`, delete after 7 days. <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/managementpolicies>

**Alternatives.** Cool/archive actions are out of scope for this drill (that is e02).

**The usual mistake.** Putting `deleteAfterDays` on a version action, or hard-coding `7` so the parameter is unused.
