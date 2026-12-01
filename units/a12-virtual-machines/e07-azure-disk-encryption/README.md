# a12-e07-azure-disk-encryption `[EXPLAIN]` `[LAB]` (M)

## Goal

Explain Azure Disk Encryption (ADE) in `ANSWER.md`: what it encrypts, why it needs a Key Vault, and how it differs from server-side encryption and from encryption at host. The live ADE lab is **optional**. You can finish the exercise without deploying.

Microsoft's AZ-104 study guide **as of April 17, 2026** lists "Configure encryption at host for Azure virtual machines" under Create and configure virtual machines (<https://learn.microsoft.com/credentials/certifications/resources/study-guides/az-104>). SPEC A12 keeps that official bullet and still covers ADE until **15 September 2028** (optional live lab). After that date, ADE-encrypted disks fail to unlock across reboots. For new VMs, Learn recommends encryption at host. Source: <https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview> (retirement banner) and <https://learn.microsoft.com/azure/virtual-machines/disk-encryption-overview>.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Under **What ADE encrypts**, name OS and data disks (and temp disks/caches) inside the VM using DM-Crypt on Linux, integrated with Key Vault. Source: <https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview> and the comparison table at <https://learn.microsoft.com/azure/virtual-machines/disk-encryption-overview>.
- Under **Key Vault requirement**, say the vault must be in the same region and subscription, and must have **enabled-for-disk-encryption** / "Azure Disk Encryption for volume encryption" so the platform can unwrap keys at boot. Source: <https://learn.microsoft.com/azure/virtual-machines/windows/disk-encryption-key-vault> (the Key Vault steps apply to Linux ADE as well).
- Under **ADE versus server-side encryption**, SSE (encryption at rest / Azure Storage encryption) is **always on** for managed disks at the storage cluster; it does **not** encrypt temp disks or caches. ADE encrypts inside the guest. Source: <https://learn.microsoft.com/azure/virtual-machines/disk-encryption-overview>.
- Under **ADE versus encryption at host**, encryption at host encrypts temp disks, caches, and the compute-to-storage flow without using the VM's CPU; ADE uses the guest CPU (DM-Crypt / BitLocker). Defender for Cloud treats encryption at host as the current "healthy" host-level control. Source: the same comparison table.
- Linux ADE memory: **2 GB** when encrypting data volumes only; **8 GB** when encrypting OS and data (root ≤ 4 GB). `Standard_B1s` is **1 GiB** and is below both floors. Source: <https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview#memory-requirements>. The smallest B-family size this run verified at 8 GiB is `Standard_B2s_v2` (<https://learn.microsoft.com/azure/virtual-machines/sizes/general-purpose/bsv2-series>).
- Do not invent CLI JSON. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## What ADE encrypts`
- `## Key Vault requirement`
- `## ADE versus server-side encryption`
- `## ADE versus encryption at host`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

## Lab

Optional and costly. **Skip it** if you only need the EXPLAIN. ADE itself is free; you pay for the VM, disks, and Key Vault operations.

`up.bicep` always deploys Key Vault `kva12e07*` (Standard, `enabledForDiskEncryption`, purge protection, soft-delete, RBAC) and Log Analytics workspace `lagb-a12e07-logs` (PerGB2018, 30-day retention, course tags). The vault's AuditEvent diagnostic setting points at that workspace by resource id (`logs.id`), not at a dummy workspace. The encrypted VM is opt-in: `-DeployEncryptedVm -SshPublicKeyPath`. Example: `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeployEncryptedVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub`. Do not put a key in `up.bicepparam`. Never commit a real key.

When `-DeployEncryptedVm` is set, the lab deploys Linux `Standard_B2s_v2` (8 GiB — ADE OS+data minimum is 8 GB; `Standard_B1s` at 1 GiB is not supported), Ubuntu 22.04 LTS gen2 (an ADE-supported image), no public IP, SSH-key auth, empty NSGs, a data disk, a CustomScript that formats and mounts LUN 0 **before** ADE, the Azure Disk Encryption for Linux extension (`VolumeType: All`, `dependsOn` the CustomScript), and auto-shutdown at 1900 Pacific Standard Time.

**Linux ADE and the empty data disk.** Learn requires every data disk that ADE will encrypt to already have a filesystem and an `/etc/fstab` entry that uses a persistent name (UUID) and `nofail`, then `mount -a` / `lsblk` to prove it is mounted. Source: <https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview> (Additional VM requirements). An empty attached disk has no filesystem until you partition and format it. Source: <https://learn.microsoft.com/azure/virtual-machines/linux/attach-disk-portal> (Prepare a new empty data disk). The lab CustomScript `format-lun0` does that for LUN 0 using the Azure Linux agent symlink `/dev/disk/azure/scsi1/lun0` (and `lun0-part1` after GPT). Source: <https://learn.microsoft.com/troubleshoot/azure/virtual-machines/linux/troubleshoot-device-names-problems> (Identify disk LUNs), which the ADE overview links as Troubleshoot Linux VM device name changes. ADE `EnableEncryption` waits on that extension (`dependsOn`). This run did not live-deploy; the Bicep compile, lint, and `dependsOn` are the offline check.

**Cost class (East US, USD, Retail Prices API, queried 2026-12-01 03:37–03:39 UTC).** Month = 730 hours. Official pages: [Linux VMs](https://azure.microsoft.com/pricing/details/virtual-machines/linux/), [Managed Disks](https://azure.microsoft.com/pricing/details/managed-disks/), [Key Vault](https://azure.microsoft.com/pricing/details/key-vault/).

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| Linux B2s_v2 | `armSkuName eq 'Standard_B2s_v2' and armRegionName eq 'eastus' and priceType eq 'Consumption' and productName eq 'Virtual Machines Bsv2 Series'` | Virtual Machines Bsv2 Series / B2s v2 | **$0.0832/hour** |
| OS disk S4 | `productName eq 'Standard HDD Managed Disks' and meterName eq 'S4 LRS Disk' and armRegionName eq 'eastus'` | S4 LRS Disk | **$1.536/month** (~$0.0021/hour) |
| Data disk S4 | same S4 meter | S4 LRS Disk | **$1.536/month** (~$0.0021/hour) |
| Key Vault operations | `serviceName eq 'Key Vault' and meterName eq 'Operations'` (East US query 429 this run; other regions returned **$0.03 / 10K**; SPEC 10.7 same figure) | Operations | **$0.03 / 10,000 operations** |

| Combination | Per hour | Per 730 h month |
|---|---|---|
| Key Vault + Log Analytics (`deployEncryptedVm=false`) | ~$0 (KV ops pennies; Analytics Logs under the 5 GB/month grant) | vault soft-delete residual |
| B2s_v2 + two S4 disks + KV + workspace | ~$0.0874 | **~$63.8** |
| One 1-hour test session with the VM | **~$0.0874** + KV ops | — |

Log Analytics: SPEC 10.7 (Azure Monitor / Log Analytics, East US) lists Analytics Logs ingestion **$2.30/GB** and **first 5 GB/month free** per billing account. Key Vault AuditEvent volume in this lab is well under that grant, so the workspace is **$0** for a typical session. Official page: [Azure Monitor](https://azure.microsoft.com/pricing/details/monitor/).

One 1-hour session arithmetic: `$0.0832 + 2 × ($1.536 / 730) = $0.0832 + $0.004208… = $0.0874`. KV operations in a short lab are cents.

**Key Vault soft-delete / purge.** Soft-delete is on by default (and required). After `lab-down` deletes the group, the vault name stays reserved until you purge it or the retention (90 days here) expires. A second deploy that reuses `kva12e07*` can fail with name-in-use until you purge. Purge protection is on (Security L1), so you must wait for the retention period unless the vault was created without purge protection. Tear down the same day: `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`.

Leaving `Standard_B2s_v2` running costs about **$61/month** for compute plus two disks. Delete the same day.

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected. A02's budget must already be in place for `lab-up`.

Live deploy (vault only): `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .`. With the VM: `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeployEncryptedVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub`. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure.
