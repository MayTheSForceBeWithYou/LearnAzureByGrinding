# A12 Drills: Virtual machines

These drills make managed data-disk attachment and availability-zone pinning automatic. You will attach a data disk to an existing VM declaration and set a VM's zone until both moves are muscle memory. These skills return whenever you size disks or place compute for zone failure domains.

## How to use drills

Run `pwsh -File ../../../../scripts/rep.ps1 .` from a drill folder to copy the starter into a new timestamped `reps/` directory. Work in that copy. From the repository root, run `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>` to verify your work (`rep.ps1` prints this command). Repeat the drill on different days until you meet the target time and accuracy.

Drills have no hints. The starter fails its tests until you write the required code. If you get stuck, review the lesson, then start a fresh rep.

## Drills

1. **r01-add-data-disk** — Attach a managed data disk to an existing VM. Target: about 10 minutes per rep, 3+ reps on different days.

2. **r02-set-vm-zone** — Pin a VM declaration to an availability zone. Match disk zone affinity when the drill requires a zonal disk. Target: about 10 minutes per rep, 3+ reps on different days.
