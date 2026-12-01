# a12-e02-resize-vm-and-disks `[MODIFY]` (S)

## Goal

The starter already deploys `vm-a12e02-*` with data disk `disk-a12e02-data`. Resize the VM to **Standard_B2s** and change the data disk from Standard HDD 32 GB (`Standard_LRS`) to Standard SSD 128 GB (`StandardSSD_LRS`). Keep the VM and disk in the **same** availability zone.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- Keep `Microsoft.Compute/virtualMachines` named `vm-a12e02-*` and `Microsoft.Compute/disks` named `disk-a12e02-data`.
- `hardwareProfile.vmSize` is `Standard_B2s`.
- Disk `sku.name` is `StandardSSD_LRS` and `diskSizeGB` is **128**.
- The VM `zones` array and the disk `zones` array must be present and equal. A zonal disk can only attach to a VM in the same zone (disk resource `zones`: <https://learn.microsoft.com/azure/templates/microsoft.compute/disks>).
- Do not add a public IP. Do not change the Ubuntu image or SSH-key auth.
- Do not add a PSRule suppression.

Resizing a VM is a SKU change on `hardwareProfile.vmSize`. Expanding and changing the storage type of a managed disk is `diskSizeGB` plus `sku.name`. Learn: <https://learn.microsoft.com/azure/virtual-machines/sizes/overview> (manage VM sizes) and <https://learn.microsoft.com/azure/virtual-machines/disks-types> (Standard HDD vs Standard SSD).

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
