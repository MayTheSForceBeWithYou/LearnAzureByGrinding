# a16-e04-predict-restore-and-failover `[PREDICT]` (S)

## Goal

Read `main.bicep` and the **constructed** fixtures. Predict restore outcomes for VM `vm-a16e04` (source region **eastus**) and Site Recovery failover/failback for the replicated item (vault/target **westus2**). Do not change `main.bicep`. Do not call Azure.

## Topology

Two Recovery Services vaults:

- Backup vault `rsv-a16e04-backup` is in `eastus` (`backupVaultLocation`), the same region as source VM `vm-a16e04`. A Recovery Services vault that protects a VM must be in the VM's region. Source: <https://learn.microsoft.com/azure/backup/backup-support-matrix-iaas> (Supported backup actions: "Back up the VM to a different region" is not supported. "The VM and Recovery Services vault must be in the same region.").
- Site Recovery vault `rsv-a16e04-asr` is in `westus2` (`siteRecoveryVaultLocation`). Azure-to-Azure Site Recovery does not put the vault in the source region. Source: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-tutorial-enable-replication> ("Create a Recovery Services vault in any region, except in the source region from which you want to replicate VMs.").

Policy `pol-a16e04-vm` is AzureIaasVM V1 Daily on the Backup vault.

## Fixtures

`fixtures/restore-points.json` and `fixtures/replicated-item.json` are constructed (all-zero IDs; see `fixtures/NOTE.md`). They imitate `az backup recoverypoint list` and a Site Recovery replicated-item payload. Command reference: <https://learn.microsoft.com/cli/azure/backup/recoverypoint>. The replicated-item fixture uses documented `ReplicationProtectedItem` properties only (see <https://learn.microsoft.com/rest/api/site-recovery/replication-protected-items/get>).

| Restore point | Time (UTC) | Tier in the fixture |
|---|---|---|
| `00000000-0000-0000-0000-000000000001` | 2026-12-01T02:00:00Z | Snapshot / InstantRP |
| `00000000-0000-0000-0000-000000000002` | 2026-11-30T02:00:00Z | Vault / HardenedRP |

The replicated item is `Protected`, source fabric `eastus`, recovery fabric `westus2`, `testFailoverState: None`.

## Constraints

- **Create a new VM** restore: the new VM must be created in the **same region as the source VM**. Source: <https://learn.microsoft.com/azure/backup/backup-azure-restore-vms> (Restore options: "The new VM must be created in the same region as the source VM.").
- **Replace existing**: the current VM must exist; if it has been deleted, that option cannot be used. Same page (Replace existing: "The current VM must exist. If it's been deleted, this option can't be used.").
- **Cross Region restore** uses vault-tier data only. Snapshots are not replicated to the secondary region. Same page (Cross Region: "During the backup, snapshots aren't replicated to the secondary region. Only the data stored in the vault is replicated. So secondary region restores are only vault tier restores.").
- **Failover is not automatic.** Source: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-common-questions> ("Is failover automatic? Failover isn't automatic. You can start a failover with a single click in the portal, or use PowerShell to trigger a failover.").
- A **test failover** does not stop replication; clean up the test VMs when finished. Source: <https://learn.microsoft.com/azure/site-recovery/site-recovery-test-failover-to-azure> ("A test failover doesn't impact ongoing replication, or your production environment." and "click Cleanup test failover").
- After a real failover, VMs in the target region start **unprotected**. Reprotect, then fail back. The **source-region VM must be shut down** before failback. Sources: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-how-to-reprotect> and <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-tutorial-failback> ("Source region VM must be shut down before attempting a failback").

Required `ANSWER.md` headings (exact lines):

- `## Create new VM restore region`
- `## Replace existing if the VM is gone`
- `## Cross-region restore from a snapshot-tier point`
- `## Is Site Recovery failover automatic`
- `## Test failover and replication`
- `## Failback prerequisites`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work (`ANSWER.md` headings). `verify-all.ps1` is the author tool; an untouched `[PREDICT]` starter is supposed to **pass** it (docs/AUTHORING-INFRA.md, section 7 "verify-all rules").
