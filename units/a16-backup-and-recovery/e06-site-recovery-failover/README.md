# a16-e06-site-recovery-failover `[EXPLAIN]` `[LAB]` (M)

## Goal

Explain Azure-to-Azure Site Recovery: vault placement, cache storage, failover, test failover, reprotect, and failback. Record that in `ANSWER.md`. Do not change `main.bicep`.

The **default path** is this write-up plus Microsoft Learn (no live replication). Reading: <https://learn.microsoft.com/training/modules/intro-to-azure-site-recovery/> and the A2A tutorial <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-tutorial-enable-replication>. The live lab is **optional** and same-day.

## Constraints

- **Vault region.** Create the Recovery Services vault in any region **except** the source VM region. Recommend the target location equal the vault location. Source: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-tutorial-enable-replication> ("Create a Recovery Services vault in any region, except in the source region") and <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-how-to-enable-replication> ("We recommend that you keep the target location the same as the Recovery Services vault location.").
- **Cache storage** sits in the **source** region. All changes on the source VMs go to cache storage before they replicate to the target. Source: the how-to page ("Site Recovery needs extra storage account called cache storage in the source region.").
- **Failover is not automatic.** Source: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-common-questions> ("Is failover automatic? Failover isn't automatic.").
- **Test failover** does not stop replication; clean it up. Source: <https://learn.microsoft.com/azure/site-recovery/site-recovery-test-failover-to-azure>. A real failover is a portal **Failover** action; after it, VMs start in the target region **unprotected**. Source: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-how-to-reprotect>.
- **Failback** requires reprotect first, then failover back. The **source-region VM must be shut down** before failback. Source: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-tutorial-failback>.
- VM size: Site Recovery needs **at least two active vCPUs and 1 GiB RAM**. `Standard_B1s` (1 vCPU) is not eligible; the optional lab uses `Standard_B2s`. Ubuntu 22.04 LTS is listed as supported. Source: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-support-matrix>.
- Do not invent portal output. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## Vault region versus source region`
- `## Cache storage region`
- `## Failover is not automatic`
- `## Test failover versus planned failover`
- `## Reprotect and failback`
- `## Cost of leaving replication on`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work (`ANSWER.md` headings). `verify-all.ps1` is the author tool; an untouched `[EXPLAIN]` starter is supposed to **pass** it (docs/AUTHORING-INFRA.md, section 7 "verify-all rules").

## Lab

Optional. **Cost class:** Azure Site Recovery Azure-to-Azure (instance fee free **31 days**, then **$25/month**) plus replication storage, egress, and any failover/test-failover **compute**. `up.bicep` deploys a Recovery Services vault in **`targetLocation` default `westus2`** (lab-up overlays only `location`, so the vault stays out of the source region) with LRS `backupstorageconfig` and soft delete Enabled / 14 days. `deploySourceVm` default **false**. The source VM, if enabled, is Linux `Standard_B2s` in `.lab-env.json` location (course labs: East US), no public IP, SSH-key auth, empty NSGs, auto-shutdown 19:00 Eastern Standard Time. Cache storage is **not** in the template; create it in the source region in the portal when you enable replication. Example: `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeploySourceVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub`. Do not put a key in `up.bicepparam`. Never commit a real key.

Do **not** leave replication enabled overnight. Day 32 starts the instance fee. Cleanup test failover, disable replication, delete failed-over VMs, then tear down the same day. If Backup items exist on the vault, including soft-deleted items, those items may need to be handled or purged before the vault can be deleted; check the delete result and the Learn page (do not assume which state blocks deletion). In Azure public regions you cannot disable soft delete. Sources: <https://learn.microsoft.com/azure/backup/backup-azure-delete-vault>, <https://learn.microsoft.com/azure/backup/backup-azure-enhanced-soft-delete-about>.

**Cost class (East US, USD, Retail Prices API, queried 2026-12-01 19:20 UTC).** Month = 730 hours. Official page: [Site Recovery](https://azure.microsoft.com/pricing/details/site-recovery/). The first **31 days** of the ASR instance fee are free per protected instance (SPEC 10.7 and that pricing page; the Retail API lists only the post-trial meter). Storage, transactions, egress, and failover compute **still bill during those 31 days**.

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| ASR Azure VM replicated to Azure | `serviceName eq 'Azure Site Recovery' and armRegionName eq 'eastus'` | VM Replicated to Azure | **$25.00/month** (after 31 free days) |
| Linux B2s | `armSkuName eq 'Standard_B2s' and armRegionName eq 'eastus' and priceType eq 'Consumption'` | Virtual Machines BS Series | **$0.0416/hour** |
| OS disk | `productName eq 'Standard HDD Managed Disks' and meterName eq 'S4 LRS Disk' and armRegionName eq 'eastus'` | S4 LRS Disk | **$1.536/month** (~$0.0021/hour) |

| Combination | Notes |
|---|---|
| First 31 days, short lab, small disk, brief test failover, same-day teardown | Often **under ~$1–$2** (storage/egress vary). SPEC 10.7. |
| Replication left on past day 31 | Add **$25/month** per VM, plus storage/egress, plus any leftover failover VM. |
| B2s Linux + S4 disk (VM running, no replication) | ~$0.0437/hour, ~$31.90/730 h |

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected (plus any target-region resources Site Recovery creates when you enable replication or fail over — delete those too). A02's budget must already be in place for `lab-up`.

Live deploy is `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .` after `.lab-env.json` exists and the A02 budget is in place. Tear down the same day: `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`. `down.ps1` prints Recovery Services vault soft-delete warnings. Confirm leftovers: `pwsh -File ../../../scripts/lab/lab-sweep.ps1`.
