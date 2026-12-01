# A12: Virtual machines, disks, and scale sets

## Advance organizer

You have built VNets, NSGs, DNS, and load balancers. This unit teaches Azure virtual machines: create a B-series Linux VM in Bicep, manage sizes and managed disks, place VMs in availability zones or availability sets, declare a scale set, configure encryption at host (the AZ-104 VM bullet as of 17 April 2026), and move a VM across resource group, subscription, or region with portal or CLI. Azure Disk Encryption (ADE) stays as an optional lab only. After this unit you can deploy a small lab VM with mandatory auto-shutdown, reason about zone-pinned disks, and tear every lab down the same day.

You must already know: **A00**, **A01**, **A02**, **A09** (VNets and public IPs), **A10** (NSGs, Bastion), and **A11** (DNS and load balancing).

After this unit you can:
- Declare a Linux VM with NIC, OS disk, optional data disk, and DevTest Labs auto-shutdown
- Resize a VM and grow managed disks without inventing portal output
- Contrast availability zones with availability sets, and pin a VM or disk to a zone
- Declare a Virtual Machine Scale Set and name what you pay for
- Configure encryption at host for Azure virtual machines (AZ-104 study guide)
- Move a VM to another RG, subscription, or region with portal or CLI only
- Optionally run the ADE lab and contrast ADE with encryption at host

## Foundations

### Create a VM (B-series, auto-shutdown required)

A **virtual machine** is compute plus disks plus a NIC in a subnet. Course labs use **B-series** sizes only—no D-series "to be safe," no VPN gateway, no Azure Firewall. Auto-shutdown is mandatory on every lab VM (SPEC section 10). Learn: "The auto-shutdown feature for Azure VMs can help reduce costs by shutting down the VMs during off hours when they aren't needed and automatically restarting them when they're needed again." Source: <https://learn.microsoft.com/azure/virtual-machines/auto-shutdown-vm>. Default time zone in CLI samples is UTC unless you set one.

```bicep
param location string = resourceGroup().location
param adminUsername string
@secure()
param sshPublicKey string

resource nic 'Microsoft.Network/networkInterfaces@2024-05-01' = {
  name: 'lagb-nic-batch'
  location: location
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'lagb-vnet-batch', 'compute')
          }
        }
      }
    ]
  }
}

resource vm 'Microsoft.Compute/virtualMachines@2026-04-01' = {
  name: 'lagb-vm-batch'
  location: location
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B1ms'
    }
    osProfile: {
      computerName: 'lagb-vm-batch'
      adminUsername: adminUsername
      linuxConfiguration: {
        disablePasswordAuthentication: true
        ssh: {
          publicKeys: [
            {
              path: '/home/${adminUsername}/.ssh/authorized_keys'
              keyData: sshPublicKey
            }
          ]
        }
      }
    }
    storageProfile: {
      imageReference: {
        publisher: 'Debian'
        offer: 'debian-12'
        sku: '12-gen2'
        version: 'latest'
      }
      osDisk: {
        createOption: 'FromImage'
        diskSizeGB: 64
        managedDisk: {
          storageAccountType: 'StandardSSD_LRS'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic.id
        }
      ]
    }
  }
}

resource shutdown 'Microsoft.DevTestLab/schedules@2018-09-15' = {
  name: 'shutdown-computevm-${vm.name}'
  location: location
  properties: {
    status: 'Enabled'
    taskType: 'ComputeVmShutdownTask'
    dailyRecurrence: {
      time: '2100'
    }
    timeZoneId: 'UTC'
    targetResourceId: vm.id
    notificationSettings: {
      status: 'Disabled'
    }
  }
}
```

**Cost (SPEC 10.7 East US, same-day teardown):** Auto-shutdown / move-VM labs use a B-series size at about **$0.0125/h**. The optional ADE lab VM is about **$0.0874/h** (~**$0.17–$0.18** for a two-hour run); leave that VM running and compute is about **$61/month** plus about **$3.07/month** in disks. Disks and public IPs keep billing after compute stops until you delete them. ADE itself is free; Key Vault operations also bill—delete the vault with the lab. Tear down with `lab-down` after each `[LAB]`. Cite also [Linux VM pricing](https://azure.microsoft.com/pricing/details/virtual-machines/linux/), [Managed Disks](https://azure.microsoft.com/pricing/details/managed-disks/), [Key Vault](https://azure.microsoft.com/pricing/details/key-vault/), [IP addresses](https://azure.microsoft.com/pricing/details/ip-addresses/).

### Sizes and managed disks

`hardwareProfile.vmSize` is the SKU. Changing size can require a deallocate. Managed disks are the durable volumes: "With managed disks, you only have to specify the disk type and the disk size, then provision the disk." And: "There are five types of managed disks: Ultra Disks, Premium solid-state drives (SSD) v2, Premium SSD, Standard SSD, and Standard hard disk drives (HDD)." Source: <https://learn.microsoft.com/azure/virtual-machines/managed-disks-overview>. Roles: **OS disk** (boot), **data disk** (app data; attach by LUN), **temporary disk** (ephemeral; not a managed disk). You can expand a managed disk; "Shrinking an existing disk isn't supported and might result in data loss." Source: <https://learn.microsoft.com/azure/virtual-machines/windows/expand-disks>. When you pin a VM to an availability zone, choose disk redundancy and zone settings that match that placement choice.

### Availability zones vs availability sets vs scale sets

| Option | What it is | What you pay for |
|--------|------------|------------------|
| Availability zone | Physically separate datacenter in a region; pin `zones: ['1']` (or 2) on VM/disk | The VM and disks. "Azure doesn't charge for data transfer between availability zones in the same region, whether you use private or public IP addressing." |
| Availability set | Logical grouping into fault/update domains inside one datacenter | "There is no cost for the Availability Set itself, you only pay for each VM instance that you create." |
| Scale set (VMSS) | Managed set of identical VMs; Uniform or Flexible orchestration | "There is no cost for the scale set itself, you only pay for each VM instance that you create." |

Zone transfer quote: <https://learn.microsoft.com/azure/reliability/availability-zones-overview>. Set/scale-set quotes: <https://learn.microsoft.com/azure/virtual-machines/availability>. Zones: "Many Azure regions provide availability zones, which are separated groups of datacenters within a region." Source: <https://learn.microsoft.com/azure/reliability/availability-zones-overview>. Most supported regions list three zones on that page's table; some list more (East US 2 lists four). Orchestration mode is fixed at create: "The orchestration mode is defined when you create the scale set and cannot be changed or updated later." Source: <https://learn.microsoft.com/azure/virtual-machine-scale-sets/overview>.

### Encryption at host

AZ-104 (skills measured as of 17 April 2026) lists **Configure encryption at host for Azure virtual machines** under Create and configure virtual machines. Source: <https://learn.microsoft.com/credentials/certifications/resources/study-guides/az-104>.

Learn: "When you enable encryption at host, that encryption starts on the VM host itself, the Azure server that your VM is allocated to." "The data for your temporary disk and OS/data disk caches are stored on that VM host." "After enabling encryption at host, all this data is encrypted at rest and flows encrypted to the Storage service, where it's persisted." "Essentially, encryption at host encrypts your data from end-to-end." "Encryption at host doesn't use your VM's CPU and doesn't impact your VM's performance." Source: <https://learn.microsoft.com/azure/virtual-machines/disk-encryption>. Temporary disks and ephemeral OS disks use platform-managed keys when you enable it; OS and data disk caches follow the disk's platform- or customer-managed key choice on that same page. Register the subscription feature before you enable it on a VM or scale set; existing VMs must be deallocated and reallocated to pick it up. How-to: <https://learn.microsoft.com/azure/virtual-machines/disks-enable-host-based-encryption-portal>.

Encryption at host and ADE are mutually exclusive on the same VM. Learn restrictions: "Can't be enabled on virtual machines (VMs) or virtual machine scale sets that currently or ever had Azure Disk Encryption enabled." And: "Azure Disk Encryption can't be enabled on disks that have encryption at host enabled." Same disk-encryption page (and the portal how-to).

### Azure Disk Encryption (optional lab)

**ADE** encrypts OS/data volumes inside the guest (BitLocker on Windows, DM-Crypt on Linux) with keys in **Key Vault**. Windows FAQ: "There's no charge for encrypting VM disks with Azure Disk Encryption, but there are charges associated with the use of Azure Key Vault." Source: <https://learn.microsoft.com/azure/virtual-machines/windows/disk-encryption-faq>. ADE is free; Key Vault and compute still bill (SPEC 10.7 rates above)—delete the vault with the lab. Learn: "Azure Disk Encryption is scheduled for retirement on September 15, 2028." "Until that date, you can continue to use Azure Disk Encryption without disruption." Source: <https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview>. Linux ADE has a memory floor on that page: **2 GB** for "Linux VMs when only encrypting data volumes" and **8 GB** for "Linux VMs when encrypting both data and OS volumes, and where the root (/) file system usage is 4 GB or less." Size ADE labs from that table—not from the smallest B-series compute rate. Optional costly `[LAB]` e07 ships `up.bicep` / `lab-up` / `lab-down` (`-DeployEncryptedVm`, `-SshPublicKeyPath`).

### Move a VM (portal / CLI only)

Moving a VM to another **resource group or subscription** uses Resource Manager move (portal, CLI, PowerShell, REST). "Moving a resource only changes its associated resource group and doesn't alter the physical region of the resource." Source: <https://learn.microsoft.com/azure/azure-resource-manager/management/move-resource-group-and-subscription>. Cross-subscription moves need the same Entra tenant. Cross-**region** moves use Azure Resource Mover (or rebuild), not a simple `az resource move`. During RG/subscription move, source and destination groups lock; the VM keeps running.

## Worked example: Stopped from the OS vs deallocated

You finish a lab on `lagb-vm-batch` and shut the guest down with `shutdown` inside Linux (or call Power Off). The portal shows **Stopped** (also called Stopped (Allocated) / PoweredOff). Compute still bills. Learn's power-state table: for **Stopped**, "The virtual machine is allocated on a host but not running. Also called PoweredOff state or Stopped (Allocated). This state can be result of invoking the `PowerOff` API operation or invoking shutdown from within the guest OS." Billing column: **Billed**. Source: <https://learn.microsoft.com/azure/virtual-machines/states-billing>.

You then **deallocate** from the portal or `az vm deallocate`. Power state **Deallocated**: "The virtual machine has released the lease on the underlying hardware." Billing: **Not billed*** for instance usage, with the footnote "* Some Azure resources, such as Disks and Networking continue to incur charges." Same page. Auto-shutdown schedules deallocate-style stop so compute stops; disks and any public IP still meter until deleted (SPEC 10.7).

**The plausible wrong reading.** You might expect any stopped VM to stop billing. Guest shutdown alone leaves the VM allocated on a host, so compute keeps billing until the VM is deallocated.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| Stopped vs deallocated | Guest shutdown / PowerOff keeps the host lease and bills compute. Deallocate releases the lease; disks and networking can still bill. |
| Encryption at host vs ADE | Host encrypts temp disk and OS/data caches on the VM host end-to-end. ADE encrypts inside the guest with Key Vault. They cannot share a VM (Learn restrictions). |
| ADE vs SSE | ADE encrypts inside the guest with Key Vault secrets; SSE encrypts at the storage layer (platform- or customer-managed key). |
| Zone vs set | Zone is a separate datacenter. Set is fault/update domains in one datacenter. |
| RG move vs region move | RG/subscription move changes the resource ID path only. Region change needs Resource Mover or rebuild. |
| Scale set resource vs instances | The scale set object is free; each VM instance, disk, and NIC bills. |

## Official docs

These are reference, not the reading. The lesson is the reading; the links are where you go to confirm or go deeper.

- [Auto-shutdown a VM](https://learn.microsoft.com/azure/virtual-machines/auto-shutdown-vm)
- [Managed disks overview](https://learn.microsoft.com/azure/virtual-machines/managed-disks-overview)
- [Expand virtual hard disks](https://learn.microsoft.com/azure/virtual-machines/windows/expand-disks)
- [Availability zones overview](https://learn.microsoft.com/azure/reliability/availability-zones-overview)
- [Availability options](https://learn.microsoft.com/azure/virtual-machines/availability)
- [Virtual Machine Scale Sets overview](https://learn.microsoft.com/azure/virtual-machine-scale-sets/overview)
- [AZ-104 study guide](https://learn.microsoft.com/credentials/certifications/resources/study-guides/az-104)
- [Managed disk encryption (encryption at host)](https://learn.microsoft.com/azure/virtual-machines/disk-encryption)
- [Enable encryption at host (portal)](https://learn.microsoft.com/azure/virtual-machines/disks-enable-host-based-encryption-portal)
- [ADE for Windows FAQ](https://learn.microsoft.com/azure/virtual-machines/windows/disk-encryption-faq)
- [ADE for Linux overview](https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview)
- [Move resources](https://learn.microsoft.com/azure/azure-resource-manager/management/move-resource-group-and-subscription)
- [States and billing status](https://learn.microsoft.com/azure/virtual-machines/states-billing)
- [Move VMs across regions](https://learn.microsoft.com/azure/resource-mover/tutorial-move-region-virtual-machines)

## Check yourself

1. **You shut down a Linux VM from inside the guest OS only. Does Azure stop charging for compute?**
2. **Can you enable encryption at host on a VM that already has (or once had) Azure Disk Encryption?**
3. **Does an availability set resource incur an hourly platform fee with zero VMs in it?**
4. **Can you change Uniform orchestration to Flexible after the scale set exists?**
5. **Is ADE still usable before September 15, 2028?**

<details>
<summary>Answers</summary>

1. No. Guest shutdown yields Stopped (Allocated), which Learn bills for instance usage until you deallocate.
2. No. Learn: encryption at host can't be enabled on VMs or scale sets that currently or ever had ADE enabled.
3. No. Learn: no cost for the availability set itself—only for VM instances.
4. No. Orchestration mode is set at create and cannot be changed later.
5. Yes. Learn: ADE is scheduled for retirement on September 15, 2028; until that date you can continue to use it without disruption. Optional e07 lab only.

</details>

## Takeaways

- Every lab VM uses B-series, auto-shutdown, and same-day `lab-down`; no VPN, Firewall, or D-series padding.
- Guest shutdown still bills compute; deallocate releases the host lease, while disks and PIPs can keep billing until deleted.
- Zones pin hardware to a datacenter; sets spread fault domains; scale sets manage many identical VMs.
- Encryption at host is the AZ-104 VM encryption objective; ADE remains optional until 15 September 2028 and cannot share a VM with encryption at host. ADE is free; Key Vault and compute still bill—tear the vault down with the lab.
- RG/subscription moves are portal/CLI Resource Manager operations; region moves are a different toolpath.

## Exercises

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-linux-vm-auto-shutdown | WRITE | S | Linux VM with mandatory auto-shutdown |
| 2 | e02-resize-vm-and-disks | MODIFY | S | Change size and disk capacity |
| 3 | e03-vmss-across-zones | WRITE | S | Scale set spanning zones |
| 4 | e04-broken-zone-disk-attach | BUG | S | Why won't this disk attach? |
| 5 | e05-predict-vm-placement | PREDICT | S | Where does Azure place this VM? |
| 6 | e06-move-vm-resource-group | CLI, PORTAL, LAB | M | Move a VM to another resource group |
| 7 | e07-azure-disk-encryption | EXPLAIN, LAB | M | Optional ADE lab (`-DeployEncryptedVm`, `-SshPublicKeyPath`) |

## Drills

| # | Folder | Skill |
|---|--------|-------|
| 1 | r01-add-data-disk | Attach a managed data disk to an existing VM |
| 2 | r02-set-vm-zone | Pin a VM declaration to an availability zone |
