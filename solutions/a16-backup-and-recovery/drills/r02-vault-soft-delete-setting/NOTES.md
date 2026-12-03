# Notes

**Why it is correct.** Vault `vaultName` SKU RS0/Standard plus child `backupconfig` named `vaultconfig` with soft delete Enabled and 14 days. Public regions cannot disable soft delete; 14 days is the default (free). Source: backup-azure-enhanced-soft-delete-about, fetched 2026-12-01.

**Numbers / SKUs.** Soft-delete retention 14–180 days; 14 is free; longer is billed. This drill uses 14.

**Alternatives.** The Recovery Services vault resource also exposes `properties.securitySettings.softDeleteSettings` (`softDeleteState`, `softDeleteRetentionPeriodInDays`, `enhancedSecurityState`) in the 2024-04-01 API (Learn template reference); the tests grade the `backupconfig` child instead. `backupconfig` exists only for Recovery Services vaults. A Backup vault (`Microsoft.DataProtection/backupVaults`) has no `backupconfig`; it uses `properties.securitySettings.softDeleteSettings` with `state` and `retentionDurationInDays`.

**The usual mistake.** Omitting the child (soft delete is a default at runtime, but the tests require the declared setting) or naming the child anything other than `vaultconfig`.
