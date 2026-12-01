# a12-r02-set-vm-zone `[DRILL]` (XS)

## Skill

Pin the given VM and its data disk to availability zone **3**. Add output `pinnedZone` with value `3`. A zonal disk must use the same zone as the VM. Disk `zones`: <https://learn.microsoft.com/azure/templates/microsoft.compute/disks>. Zones: <https://learn.microsoft.com/azure/virtual-machines/availability#availability-zones>.

## Rules

Fresh copy via `scripts/rep.ps1`. You may consult `az --help` and Microsoft Learn. No live Azure. No hints.

## Target

About 8 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
