# a16-e05-backup-and-restore-vm `[CLI]` `[PORTAL]` `[LAB]` (M)

## Goal

Enable Azure Backup on a cheap VM, restore from a recovery point, and look at backup reports and alerts. Record what you did in `ANSWER.md`. Do not change `main.bicep`. Do not invent CLI JSON.

The default path is the Microsoft Learn sandbox plus this write-up. The live lab is **optional** and same-day. Sandbox module: <https://learn.microsoft.com/training/modules/protect-virtual-machines-with-azure-backup/>. Study guide (skills measured as of April 17, 2026): <https://learn.microsoft.com/credentials/certifications/resources/study-guides/az-104>.

## Constraints

- **Enable backup (CLI).** `az backup protection enable-for-vm --policy-name <policy> --resource-group <rg> --vault-name <vault> --vm <vm>`. Reference: <https://learn.microsoft.com/cli/azure/backup/protection#az-backup-protection-enable-for-vm>. The lab deploys policy `pol-a16e05-vm` (AzureIaasVM V1 Daily 02:00 UTC, 30 days, instant 2) but does **not** enable protection. Enabling protection starts the **monthly** Azure VM Protected Instance meter.
- **Restore (CLI).** `az backup restore restore-disks` restores disks from a recovery point into a staging storage account. Reference: <https://learn.microsoft.com/cli/azure/backup/restore#az-backup-restore-restore-disks>. Portal restore options (Create a new VM / Restore disk / Replace existing) are on <https://learn.microsoft.com/azure/backup/backup-azure-restore-vms>. Create a new VM is in the **same region as the source VM**.
- **Reports (portal).** Backup reports need a Log Analytics workspace and vault diagnostics. After the first push, wait: initial data can take up to 24 hours; the current partial day is not shown. Source: <https://learn.microsoft.com/azure/backup/backup-azure-configure-reports>.
- **Alerts (portal).** Use Azure Monitor alerts for Azure Backup (security alerts such as delete backup data; job-failure alerts for backup/restore failures). Classic vault Backup Alerts are deprecated (31 March 2026). Source: <https://learn.microsoft.com/azure/backup/monitoring-and-alerts-overview>.
- Do not invent CLI output. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## Enable VM backup`
- `## Restore option used`
- `## Backup reports`
- `## Backup alerts`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

## Lab

Optional. **Cost class:** Recovery Services vault + Azure Backup VM protected instance (monthly) + Standard LRS backup storage, plus an optional Linux `Standard_B1s` VM. `up.bicep` deploys the vault (LRS `backupstorageconfig`, soft delete Enabled / 14 days, policy `pol-a16e05-vm`) with `deployProtectedVm` default **false**. There is no location override in `up.bicep`; lab-up overlays `.lab-env.json` location. A live backup needs the VM: Linux `Standard_B1s`, no public IP, SSH-key auth only, password auth off, empty NSGs, auto-shutdown 19:00 Eastern Standard Time. Pass `-DeployProtectedVm -SshPublicKeyPath` through lab-up. Example: `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeployProtectedVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub`. Do not put a key in `up.bicepparam`. Never commit a real key.

Do **not** leave protection enabled. Stop backup and delete backup data the same day. Soft-deleted items are kept **14 days** by default (configurable 14–180 days). A vault with items, including soft-deleted items, may need those items handled or purged before the vault can be deleted; check the delete result and the Learn page (do not assume which state blocks deletion). In Azure public regions you **cannot disable soft delete** from the portal or current clients. Sources: <https://learn.microsoft.com/azure/backup/backup-azure-delete-vault>, <https://learn.microsoft.com/azure/backup/backup-azure-enhanced-soft-delete-about>.

**Cost class (East US, USD, Retail Prices API, queried 2026-12-01 19:20 UTC).** Month = 730 hours. Official pages: [Backup](https://azure.microsoft.com/pricing/details/backup/), [Linux VMs](https://azure.microsoft.com/pricing/details/virtual-machines/linux/), [Managed Disks](https://azure.microsoft.com/pricing/details/managed-disks/).

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| Azure VM backup instance | `serviceName eq 'Backup' and armRegionName eq 'eastus' and contains(meterName,'VM')` | Azure VM Protected Instance | **$10.00/month** |
| Backup LRS storage | `serviceName eq 'Backup' and armRegionName eq 'eastus' and contains(meterName,'Data Stored') and priceType eq 'Consumption'` | Standard LRS Data Stored | **$0.0224/GB-month** |
| Linux B1s | `armSkuName eq 'Standard_B1s' and armRegionName eq 'eastus' and priceType eq 'Consumption'` | Virtual Machines BS Series | **$0.0104/hour** |
| OS disk | `productName eq 'Standard HDD Managed Disks' and meterName eq 'S4 LRS Disk' and armRegionName eq 'eastus'` | S4 LRS Disk | **$1.536/month** (~$0.0021/hour) |

| Combination | Notes |
|---|---|
| Vault only (`deployProtectedVm=false`, no protection) | Vault itself is not a listed consumption meter here. If the vault has items, including soft-deleted items, check the delete result and the Learn page; those items may need to be handled or purged first. |
| Enable backup on the B1s VM | **Up to ~$10 in the month you protect a VM**, plus cents of LRS storage for a small disk. The instance fee is **monthly**, not hourly (SPEC 10.7). |
| B1s Linux + S4 disk (VM running, no backup) | ~$0.0125/hour, ~$9.13/730 h |

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected. A02's budget must already be in place for `lab-up`.

Live deploy is `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .` after `.lab-env.json` exists and the A02 budget is in place. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure.

Teardown (same day): stop protection and delete backup data, delete restored disks/VMs, then `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`. `down.ps1` prints Recovery Services vault soft-delete warnings. Confirm leftovers: `pwsh -File ../../../scripts/lab/lab-sweep.ps1`.
