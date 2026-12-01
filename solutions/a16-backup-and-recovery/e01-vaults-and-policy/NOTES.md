# Notes

**Why it is correct.** Recovery Services vault `rsv-a16e01-vault` (`sku.name: 'RS0'`, `tier: 'Standard'`) plus Backup vault `dpv-a16e01-vault` (`identity.type: 'SystemAssigned'`, VaultStore LocallyRedundant) plus AzureIaasVM V1 Daily policy `pol-a16e01-vm` at 02:00 UTC, 30-day retention, instant restore 2. RSV SKU does not set storage redundancy (ARM template `sku.name`). Backup vaults are the Data Protection vault for newer workloads, not IaaS VM backup.

**Numbers / SKUs.** API `2024-04-01` (compiled under Bicep 0.49.2). Instant restore 1–5 for Standard V1, default 2 (Learn backup-azure-vms-automation, fetched 2026-12-01). Schedule and retention times both `2025-01-01T02:00:00Z`.

**Alternatives.** Bicep samples sometimes set `sku.name: 'Standard'` only; ARM documents RS0 + Standard. A GRS Backup vault would cost more; LRS matches SPEC 10.7 lab preference. Enhanced V2 (`policyType: 'V2'`) allows a longer instant-restore window; this exercise is V1.

**The usual mistake.** Putting IaaS VM backup on the Backup vault, using Enhanced V2 when the tests ask for V1, or setting `scheduleRunTimes` without matching `retentionTimes`.
