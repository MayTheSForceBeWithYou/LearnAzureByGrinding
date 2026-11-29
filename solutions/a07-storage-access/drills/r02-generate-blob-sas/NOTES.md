# Notes

**Why it is correct.** `Assert-LabContext -Scope Resource` first. `az storage blob generate-sas` with `--permissions r`, `--https-only`, and `--expiry`. No `--as-user`.

**Numbers / SKUs.** No SKU. Live practice uses the e04 lab.

**Alternatives.** A user-delegation SAS (`--as-user`) is a different token type and fails the test.

**The usual mistake.** Omitting `--https-only` or `--permissions r`.
