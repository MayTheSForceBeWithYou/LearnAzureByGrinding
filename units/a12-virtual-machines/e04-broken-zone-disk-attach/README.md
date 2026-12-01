# a12-e04-broken-zone-disk-attach `[BUG]` (S)

## Goal

The data disk is in a different availability zone from the VM, so the attach is invalid. Put `vm-a12e04-*` and `disk-a12e04-data` in the **same** zone, and explain the defect in `ANSWER.md`.

> **This starter is supposed to fail its tests, on purpose.** This is a `[BUG]`. The template already has the VM and data disk; they compile. They sit in different availability zones, so the attach is invalid. Tests fail until you put both in the same zone. Nothing to uncomment or delete.

## Constraints

- Keep the zonal Linux VM `vm-a12e04-*` and the data disk `disk-a12e04-data`.
- The VM `zones` array and the disk `zones` array must be equal and non-empty. A zonal managed disk attaches only to a VM in that same zone. Disk `zones` property: <https://learn.microsoft.com/azure/templates/microsoft.compute/disks>. Availability zones are physically separate datacenters in a region: <https://learn.microsoft.com/azure/virtual-machines/availability#availability-zones>.
- Graded in Pester. Do not add a PSRule suppression.
- `ANSWER.md` uses the headings below.

Required `ANSWER.md` headings (exact lines):

- `## What was wrong`
- `## Mechanism`
- `## Which tool showed it`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
