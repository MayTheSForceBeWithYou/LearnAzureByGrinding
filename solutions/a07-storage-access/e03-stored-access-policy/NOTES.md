# Notes

**Why it is correct.** `Assert-LabContext -Scope Resource` runs before any `az` call. Then `az storage container policy create` and `az storage container generate-sas --policy-name`. No `--as-user`: a stored access policy applies only to a service SAS signed with the account key.

**Numbers / SKUs.** No SKU. Live practice uses the e04 lab (the only account in this unit with `allowSharedKeyAccess: true`).

**Alternatives.** `az storage blob generate-sas --policy-name` is also documented; this exercise grades the container command.

**The usual mistake.** Passing `--as-user` (that is a user-delegation SAS and cannot carry `si`) or calling `az` before the resource-scope guard.
