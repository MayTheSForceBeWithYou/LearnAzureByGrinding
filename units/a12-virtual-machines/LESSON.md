# A12: Virtual machines, disks, and scale sets

## Advance organizer

You have built VNets, NSGs, DNS, and load balancers. This unit teaches Azure virtual machines: create a B-series Linux VM in Bicep, manage sizes and managed disks, place VMs in availability zones or availability sets, declare a scale set, explain Azure Disk Encryption (ADE), and move a VM across resource group, subscription, or region with portal or CLI. After this unit you can deploy a small lab VM with mandatory auto-shutdown, reason about zone-pinned disks, and tear every lab down the same day.

You must already know: **A00**, **A01**, **A02**, **A09** (VNets and public IPs), **A10** (NSGs, Bastion), and **A11** (DNS and load balancing).

After this unit you can:
- Declare a Linux VM with NIC, OS disk, optional data disk, and DevTest Labs auto-shutdown
- Resize a VM and grow managed disks without inventing portal output
- Contrast availability zones with availability sets, and pin a VM or disk to a zone
- Declare a Virtual Machine Scale Set and name what you pay for
- Explain ADE (BitLocker/DM-Crypt + Key Vault) versus server-side disk encryption
- Move a VM to another RG, subscription, or region with portal or CLI only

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

**Cost (SPEC 10.7 East US):** Lab VMs bill for compute, managed disks, and any public IP while those resources exist. Disks and public IPs keep billing after compute stops until you delete them. Leftover disk and leftover PIP monthly rates are in SPEC 10.7. Key Vault Standard operations also meter when you use ADE. Tear down with `lab-down` after each `[LAB]`. Cite also [Linux VM pricing](https://azure.microsoft.com/pricing/details/virtual-machines/linux/), [Managed Disks](https://azure.microsoft.com/pricing/details/managed-disks/), [Key Vault](https://azure.microsoft.com/pricing/details/key-vault/), [IP addresses](https://azure.microsoft.com/pricing/details/ip-addresses/).

### Sizes and managed disks

`hardwareProfile.vmSize` is the SKU. Changing size can require a deallocate. Managed disks are the durable volumes: "With managed disks, you only have to specify the disk type and the disk size, then provision the disk." And: "There are five types of managed disks: Ultra Disks, Premium solid-state drives (SSD) v2, Premium SSD, Standard SSD, and Standard hard disk drives (HDD)." Source: <https://learn.microsoft.com/azure/virtual-machines/managed-disks-overview>. Roles: **OS disk** (boot), **data disk** (app data; attach by LUN), **temporary disk** (ephemeral; not a managed disk). You can expand a managed disk; "Shrinking an existing disk isn't supported and might result in data loss." Source: <https://learn.microsoft.com/azure/virtual-machines/windows/expand-disks>. When you pin a VM to an availability zone, choose disk redundancy and zone settings that match that placement choice.

### Availability zones vs availability sets vs scale sets

| Option | What it is | What you pay for |
|--------|------------|------------------|
| Availability zone | Physically separate datacenter in a region; pin `zones: ['1']` (or 2) on VM/disk | The VM and disks. "Azure doesn't charge for data transfer between availability zones in the same region, whether you use private or public IP addressing." |
| Availability set | Logical grouping into fault/update domains inside one datacenter | "There is no cost for the Availability Set itself, you only pay for each VM instance that you create." |
| Scale set (VMSS) | Managed set of identical VMs; Uniform or Flexible orchestration | "There is no cost for the scale set itself, you only pay for each VM instance that you create." |

Zone transfer quote: <https://learn.microsoft.com/azure/reliability/availability-zones-overview>. Set/scale-set quotes: <https://learn.microsoft.com/azure/virtual-machines/availability>. Zones: "Many Azure regions provide availability zones, which are separated groups of datacenters within a region." Source: <https://learn.microsoft.com/azure/reliability/availability-zones-overview>. Most supported regions list three zones on that page's table; some list more (East US 2 lists four). Orchestration mode is fixed at create: "The orchestration mode is defined when you create the scale set and cannot be changed or updated later." Source: <https://learn.microsoft.com/azure/virtual-machine-scale-sets/overview>.

### Azure Disk Encryption

**ADE** encrypts OS/data volumes inside the guest (BitLocker on Windows, DM-Crypt on Linux) with keys in **Key Vault**. Windows FAQ: "There's no charge for encrypting VM disks with Azure Disk Encryption, but there are charges associated with the use of Azure Key Vault." Source: <https://learn.microsoft.com/azure/virtual-machines/windows/disk-encryption-faq>. You still pay for the VM, managed disks, Key Vault Standard operations, and any public IP (SPEC 10.7). ADE is distinct from **server-side encryption** of managed disks at rest. Linux ADE also has a memory floor. Learn: "Azure Disk Encryption isn't available on Basic, A-series VMs,v6 series VMs, v7 series VMs, or newer, or on virtual machines that don't meet these minimum memory requirements:" and the Memory requirements table lists **2 GB** for "Linux VMs when only encrypting data volumes" and **8 GB** for "Linux VMs when encrypting both data and OS volumes, and where the root (/) file system usage is 4 GB or less." Source: <https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview>. Size ADE labs from that table—not from the smallest B-series compute rate. Optional costly `[LAB]` ships `up.bicep` / `lab-up` / `lab-down`.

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
- [ADE for Windows FAQ](https://learn.microsoft.com/azure/virtual-machines/windows/disk-encryption-faq)
- [ADE for Linux overview](https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview)
- [Move resources](https://learn.microsoft.com/azure/azure-resource-manager/management/move-resource-group-and-subscription)
- [States and billing status](https://learn.microsoft.com/azure/virtual-machines/states-billing)
- [Move VMs across regions](https://learn.microsoft.com/azure/resource-mover/tutorial-move-region-virtual-machines)

## Check yourself

1. **You shut down a Linux VM from inside the guest OS only. Does Azure stop charging for compute?**
2. **Is ADE itself billed as a compute add-on, or do you pay only for related resources?**
3. **Does an availability set resource incur an hourly platform fee with zero VMs in it?**
4. **Can you change Uniform orchestration to Flexible after the scale set exists?**
5. **A VM is deallocated but its Standard public IP resource remains. Does the PIP meter stop?**

<details>
<summary>Answers</summary>

1. No. Guest shutdown yields Stopped (Allocated), which Learn bills for instance usage until you deallocate.
2. ADE feature is free per Learn FAQ; you pay Key Vault, VM, disks, and any PIP.
3. No. Learn: no cost for the availability set itself—only for VM instances.
4. No. Orchestration mode is set at create and cannot be changed later.
5. No. SPEC 10.7: Standard PIP bills until the IP resource is deleted; Learn's deallocate footnote also keeps networking charges in play.

</details>

## Takeaways

- Every lab VM uses B-series, auto-shutdown, and same-day `lab-down`; no VPN, Firewall, or D-series padding.
- Guest shutdown still bills compute; deallocate releases the host lease, while disks and PIPs can keep billing until deleted.
- Zones pin hardware to a datacenter; sets spread fault domains; scale sets manage many identical VMs.
- ADE is free as a feature (Key Vault and compute still bill); meet Learn's Linux ADE memory table before encrypting.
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
