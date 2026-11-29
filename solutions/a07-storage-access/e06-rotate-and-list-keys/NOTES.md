# Notes

**Why it is correct.** `Assert-LabContext -Scope Resource` first. Then `az storage account keys list`, `keys renew --key primary`, `keys renew --key secondary`. Client switches are configuration outside `az` and live under the ANSWER headings, matching Learn's **Manually rotate access keys** order.

**Numbers / SKUs.** CLI `--key` values are `primary` and `secondary`. Live practice uses the e04 lab.

**Alternatives.** Key Vault-managed rotation is the recommended production path; this exercise grades the manual two-key CLI sequence.

**The usual mistake.** Regenerating the key currently in use (clients holding the old value drop) or reversing primary/secondary.
