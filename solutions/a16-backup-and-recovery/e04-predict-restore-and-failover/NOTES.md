# Notes

**Why it is correct.** Restore-option and ASR facts are taken from Learn pages opened 2026-12-01, applied to the constructed eastus / westus2 fixtures. `main.bicep` is the neighbour topology (vault in westus2); it is not changed.

**Numbers / SKUs.** Instant restore on the neighbour policy is 2 days (Standard V1). The snapshot-tier vs vault-tier distinction is the CRR constraint.

**Alternatives.** File recovery is a separate flow and is not asked here. Zonal DR (same region, different zone) is not this fixture.

**The usual mistake.** Restoring a "new VM" into the vault region (westus2) instead of the source region (eastus), or treating a test failover as a replication stop.
