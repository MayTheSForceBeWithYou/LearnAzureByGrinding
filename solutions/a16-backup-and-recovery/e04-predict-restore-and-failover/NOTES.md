# Notes

**Why it is correct.** Restore-option and ASR facts are taken from Learn pages opened 2026-12-01, applied to the constructed eastus / westus2 fixtures. `main.bicep` is the neighbour topology (vault in westus2); it is not changed.

**Numbers / SKUs.** Instant restore on the neighbour policy is 2 days (Standard V1). The snapshot-tier vs vault-tier distinction is the CRR constraint.

**Alternatives.** File recovery is a separate flow and is not asked here. Zonal DR (same region, different zone) is not this fixture.

**The usual mistake.** Restoring a "new VM" into the vault region (westus2) instead of the source region (eastus), or treating a test failover as a replication stop.

**Scenario caveat (review).** The constructed topology puts the Recovery Services vault in `westus2` and also has Azure Backup recovery points for an `eastus` VM in that vault. Learn says the vault must be in the same region as the data source for Azure Backup (`backup-azure-arm-vms-prepare`), and the westus2 placement is only right for the Site Recovery half. The fixtures, `main.bicep` and README are unit files, so this solution keeps them as shipped and flags the mismatch in `ANSWER.md`. The fix belongs in the unit: use one vault in `eastus` for the backup half, and a separate westus2 vault for the Site Recovery half. `replicated-item.json` also carries an `automaticFailover` property that is not a real replicated-item property; the NOTE says "imitates", but a student could copy it.
