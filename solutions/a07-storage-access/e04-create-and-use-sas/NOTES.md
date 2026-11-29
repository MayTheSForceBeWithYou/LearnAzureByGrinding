# Notes

**Why it is correct.** `Assert-LabContext -Scope Resource` first. Then `az storage blob generate-sas` with the account key (no `--as-user`) and `az storage blob download --sas-token`. Lab `up.bicep` is the only file in this batch with `allowSharedKeyAccess: true`; `tags: tags` so lab-up expiry flows through.

**Numbers / SKUs.** Lab is empty StorageV2 Hot LRS. Shared-key auth is suppressed for PSRule `Azure.Storage.LocalAuth` only on this lab `up.bicep` (units and solutions copies); see `ps-rule.yaml` / `.ps-rule/` (Nathan's Option A).

**Alternatives.** `--as-user` plus `--auth-mode login` would mint a user-delegation SAS; this exercise grades an account-key service SAS.

**The usual mistake.** Passing `--as-user`, or pointing live practice at a course account that has shared-key access off.
