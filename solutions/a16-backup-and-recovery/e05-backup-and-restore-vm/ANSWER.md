# a16-e05-backup-and-restore-vm

No live capture. No vault name, SAS, or secret is recorded here. Shape-only commands.

## Enable VM backup
CLI, after the optional lab VM exists: `az backup protection enable-for-vm --policy-name pol-a16e05-vm --resource-group <rg> --vault-name <vault> --vm lagb-vm-bak`. Reference: <https://learn.microsoft.com/cli/azure/backup/protection#az-backup-protection-enable-for-vm>. The lab deploys the vault and policy; it does not enable protection. Enabling protection starts the monthly Azure VM Protected Instance meter (**$10.00/month** East US, Retail Prices API 2026-12-01 19:20 UTC). Microsoft Learn sandbox: <https://learn.microsoft.com/training/modules/protect-virtual-machines-with-azure-backup/>.

## Restore option used
`az backup restore restore-disks` restores disks from a recovery point (needs `--storage-account` in the vault region). Reference: <https://learn.microsoft.com/cli/azure/backup/restore#az-backup-restore-restore-disks>. Portal **Create a new VM** is the same region as the source VM; **Replace existing** needs the VM to still exist. Source: <https://learn.microsoft.com/azure/backup/backup-azure-restore-vms>. Do not paste restore JSON.

## Backup reports
Portal: send Recovery Services vault diagnostics to a Log Analytics workspace, then open Backup reports (Azure Monitor workbooks). Initial push can take up to 24 hours; the current partial day is not shown. Source: <https://learn.microsoft.com/azure/backup/backup-azure-configure-reports>. Delete the workspace the same day if you created one for the lab (Log Analytics is out of this lab's `up.bicep`).

## Backup alerts
Use Azure Monitor alerts for Azure Backup (security alerts such as delete backup data; job-failure alerts for backup/restore failures), not classic vault Backup Alerts (deprecated 31 March 2026). Source: <https://learn.microsoft.com/azure/backup/monitoring-and-alerts-overview>.
