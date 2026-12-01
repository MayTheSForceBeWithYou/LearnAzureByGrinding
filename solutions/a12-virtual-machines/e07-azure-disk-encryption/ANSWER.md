# a12-e07-azure-disk-encryption

ADE is scheduled to retire on **15 September 2028**. Until then it still encrypts guest volumes. Learn recommends encryption at host for new VMs. The AZ-104 study guide as of 17 April 2026 names **Configure encryption at host for Azure virtual machines**; SPEC A12 keeps that official bullet and still covers ADE as the retiring guest-encryption path (optional live lab). Sources: <https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview>, <https://learn.microsoft.com/credentials/certifications/resources/study-guides/az-104>.

## What ADE encrypts
Azure Disk Encryption encrypts the **OS disk and data disks** of an Azure VM **inside the guest**: DM-Crypt on Linux, BitLocker on Windows. The comparison table also credits ADE with temp-disk encryption, cache encryption, and encryption of data flowing between compute and storage. It uses the VM's CPU. Custom Linux images are not supported. Source: <https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview> and <https://learn.microsoft.com/azure/virtual-machines/disk-encryption-overview> (comparison table).

Linux memory floors: **2 GB** RAM for data-volume-only encryption; **8 GB** for OS+data when the root filesystem is 4 GB or less (otherwise 2× root usage). After OS encryption finishes you can resize down. `Standard_B1s` (1 GiB) is below both floors. Source: <https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview#memory-requirements>.

## Key Vault requirement
ADE stores disk encryption keys and secrets in **Azure Key Vault** in the **same region and subscription** as the VM. The vault must have the advanced access policy **enabled for disk encryption** (`--enabled-for-disk-encryption` / portal: "Azure Disk Encryption for volume encryption") so the Azure platform can retrieve the secret and unlock volumes at boot. Optional KEK (RSA) wraps the secret. Soft-delete must be on. Source: <https://learn.microsoft.com/azure/virtual-machines/windows/disk-encryption-key-vault> and the Linux ADE "Encryption key storage requirements" section.

## ADE versus server-side encryption
**Server-side encryption (SSE)** of Azure Disk Storage is **always enabled**. It encrypts OS and data disks when they persist on the storage cluster (platform-managed keys by default; customer-managed keys via a disk encryption set). SSE does **not** encrypt temp disks or disk caches, and data is not encrypted on the wire between compute and storage. ADE is guest-level volume encryption with keys you hold in Key Vault. You can use both. Source: <https://learn.microsoft.com/azure/virtual-machines/disk-encryption-overview>.

## ADE versus encryption at host
**Encryption at host** is a VM option that extends SSE: temp disks and caches are encrypted at rest, and data is encrypted on the way to the storage cluster. It does **not** use the VM CPU. Customer-managed keys go through a disk encryption set, not ADE's KEK. Microsoft Defender for Cloud currently flags encryption at host as the host-level control to enable, and Learn's ADE retirement banner says to migrate ADE VMs to encryption at host before 15 September 2028. Source: <https://learn.microsoft.com/azure/virtual-machines/disk-encryption-overview> (comparison table and retirement note).
