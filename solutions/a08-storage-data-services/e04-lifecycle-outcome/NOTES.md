# Notes

**Why it is correct.** The policy matches prefix `logs/` only. Current blobs use modification age: cool at 30, archive at 90, delete at 365. Versions delete after 14 days from creation. `data/app.log` is outside the prefix and stays Hot.

**Numbers / SKUs.** Thresholds 30 / 90 / 365 / 14 from the fixture, which follows <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/managementpolicies>

**Alternatives.** Last-access-time rules would need a different action property (`daysAfterLastAccessTimeGreaterThan`); this fixture uses modification/creation.

**The usual mistake.** Applying archive at 45 days (cool has fired, archive has not) or deleting `data/app.log` because a sibling under `logs/` would be archived.
