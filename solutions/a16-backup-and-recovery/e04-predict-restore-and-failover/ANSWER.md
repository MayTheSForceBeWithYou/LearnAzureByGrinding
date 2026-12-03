# a16-e04-predict-restore-and-failover

Fixtures are constructed (all-zero IDs). See `fixtures/NOTE.md`. Source VM region in the fixtures is **eastus**. The Backup half uses Recovery Services vault `rsv-a16e04-backup` in **eastus** (same region as the VM). The Site Recovery half uses a separate Recovery Services vault `rsv-a16e04-asr` in **westus2**, which is also the target region.

## Create new VM restore region
**eastus.** Create a new VM must be in the same region as the source VM. Source: <https://learn.microsoft.com/azure/backup/backup-azure-restore-vms> (Restore options). The backup vault `rsv-a16e04-backup` is in eastus too, because Azure Backup requires the VM and its Recovery Services vault to be in the same region (<https://learn.microsoft.com/azure/backup/backup-support-matrix-iaas>, "Back up the VM to a different region": Not supported). The westus2 vault `rsv-a16e04-asr` is the Site Recovery vault and plays no part in a Backup restore.

## Replace existing if the VM is gone
**Cannot.** Replace existing requires the current VM to exist. If it has been deleted, that option cannot be used. Same page.

## Cross-region restore from a snapshot-tier point
**No.** Cross Region restore is vault-tier only. Snapshots are not replicated to the secondary region. The snapshot-tier point `00000000-0000-0000-0000-000000000001` (InstantRP) is not a CRR source; the vault-tier point `00000000-0000-0000-0000-000000000002` (HardenedRP) is. Same page (Cross Region).

## Is Site Recovery failover automatic
**No.** Failover is not automatic. Start it in the portal or with PowerShell. Source: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-common-questions>.

## Test failover and replication
A test failover does **not** stop replication. Clean up the test VMs when finished (`Cleanup test failover`). Source: <https://learn.microsoft.com/azure/site-recovery/site-recovery-test-failover-to-azure>. The fixture `testFailoverState` is `None` (no test in progress).

## Failback prerequisites
After a real failover the target-region VM starts **unprotected**. Reprotect so it replicates back to the primary region, then fail back. The **source-region VM must be shut down** before failback. Sources: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-how-to-reprotect>, <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-tutorial-failback>.
