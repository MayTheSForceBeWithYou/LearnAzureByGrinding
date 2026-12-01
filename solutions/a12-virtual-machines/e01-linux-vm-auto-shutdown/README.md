# a12-e01-linux-vm-auto-shutdown `[WRITE]` (S)

## Goal

Write a Linux VM `vm-a12e01-*`, size `Standard_B1s`, Canonical Ubuntu 22.04 LTS gen2, on VNet `vnet-a12e01-*` (`10.12.0.0/16`) with one NIC, **no public IP**, SSH-key auth (the `sshPublicKey` parameter), a 32 GB data disk `disk-a12e01-data`, and auto-shutdown at **1900 Pacific Standard Time**.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.Compute/virtualMachines` whose name starts with `vm-a12e01-`, `hardwareProfile.vmSize` `Standard_B1s`.
- Image: publisher `Canonical`, offer `0001-com-ubuntu-server-jammy`, sku `22_04-lts-gen2` (Ubuntu 22.04 LTS gen2).
- One `Microsoft.Network/virtualNetworks` whose name starts with `vnet-a12e01-` and whose address space is `10.12.0.0/16`.
- One NIC. Do not declare a public IP, and do not set `publicIPAddress` on the NIC IP config.
- `osProfile.linuxConfiguration.disablePasswordAuthentication` is true. Put the deploy-time `sshPublicKey` parameter in `linuxConfiguration.ssh.publicKeys`. Do not put a key in this file.
- One `Microsoft.Compute/disks` named `disk-a12e01-data`, `diskSizeGB` **32**, attached as a data disk (`createOption: Attach`).
- One `Microsoft.DevTestLab/schedules` auto-shutdown: `dailyRecurrence.time` `1900`, `timeZoneId` `Pacific Standard Time`, `taskType` `ComputeVmShutdownTask`, targeting the VM. Name it `shutdown-computevm-<vmName>`.
- Location comes from `location`. Apply `tags: tags`.
- Do not add a PSRule suppression.

Auto-shutdown is a DevTest Labs compute-VM schedule, not a VM property. Template: <https://learn.microsoft.com/azure/templates/microsoft.devtestlab/schedules>. Ubuntu 22.04 LTS gen2 image URN shape: `Canonical:0001-com-ubuntu-server-jammy:22_04-lts-gen2:latest` (ADE-supported Linux images list the same URN: <https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview#supported-operating-systems>).

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

VM `Microsoft.Compute/virtualMachines@2024-03-01` named `vm-a12e01-*`, size `Standard_B1s`, Canonical jammy gen2, SSH from `sshPublicKey`. VNet `vnet-a12e01-*` `10.12.0.0/16`. Disk `disk-a12e01-data` 32 GB attached at LUN 0. Schedule `shutdown-computevm-${vm.name}`, time `1900`, `Pacific Standard Time`.

</details>
