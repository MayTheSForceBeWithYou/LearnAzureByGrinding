# Notes

**Why it is correct.** Vault `vaultName` SKU RS0/Standard plus child `backupconfig` named `vaultconfig` with soft delete Enabled and 14 days. Public regions cannot disable soft delete; 14 days is the default (free). Source: backup-azure-enhanced-soft-delete-about, fetched 2026-12-01.

**Numbers / SKUs.** Soft-delete retention 14–180 days; 14 is free; longer is billed. This drill uses 14.

**Alternatives.** `securitySettings.softDelete` on the vault resource is another ARM shape; the tests grade the `backupconfig` child.

**The usual mistake.** Omitting the child (soft delete is a default at runtime, but the tests require the declared setting) or naming the child anything other than `vaultconfig`.
