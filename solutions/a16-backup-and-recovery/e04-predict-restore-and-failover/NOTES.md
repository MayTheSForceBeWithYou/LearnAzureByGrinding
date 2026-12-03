# Notes

**Why it is correct.** Restore-option and ASR facts are taken from Learn pages opened 2026-12-01, applied to the constructed eastus / westus2 fixtures. `main.bicep` is the neighbour topology and is the same as the starter: Backup vault `rsv-a16e04-backup` in eastus (same region as the VM, as the IaaS VM backup support matrix requires) and a separate Site Recovery vault `rsv-a16e04-asr` in westus2 (A2A puts the vault in any region except the source; Microsoft recommends the vault and target location match).

**Numbers / SKUs.** Instant restore on the neighbour policy is 2 days (Standard V1). The snapshot-tier vs vault-tier distinction is the CRR constraint.

**Alternatives.** File recovery is a separate flow and is not asked here. Zonal DR (same region, different zone) is not this fixture.

**The usual mistake.** Restoring a "new VM" into the Site Recovery target region (westus2) instead of the source region (eastus), assuming one vault can hold both the eastus VM backups and the eastus-to-westus2 replication, or treating a test failover as a replication stop.

**Scenario note (SPEC 0.3.11).** Earlier versions used one vault in westus2 for both halves, which Azure Backup does not support for an eastus VM, and the replicated-item fixture carried an invented `automaticFailover` property. The unit now uses two vaults and only documented `ReplicationProtectedItem` properties (`recoveryAzureResourceGroupId` sits under the A2A `providerSpecificDetails`). The answers are unchanged.
