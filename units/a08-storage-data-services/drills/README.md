# A08 Drills: Azure Files and Blob Storage

These drills make file share snapshot management and blob lifecycle rule configuration automatic. You will create file share snapshots and declare lifecycle management policies until you can do so without hesitation. These skills are production skills: snapshots are essential for backup and recovery, and lifecycle management reduces storage costs by automatically tiering or deleting old data.

## How to use drills

Run `pwsh -File ../../../../scripts/rep.ps1 .` from a drill folder to copy the starter into a new timestamped `reps/` directory. Work in that copy. From the repository root, run `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>` to verify your work (`rep.ps1` prints this command). Repeat the drill on different days until you meet the target time and accuracy.

Drills have no hints. The starter fails its tests until you write the required code. If you get stuck, review the lesson, then start a fresh rep.

## Drills

1. **r01-file-share-snapshot** — Create a file share snapshot with `az storage share-rm snapshot --storage-account <account> --name <share>`. Understand the concept: point-in-time, read-only, incremental (only changed blocks are stored after the first snapshot). Target: about 10 minutes per rep, 3+ reps on different days.

2. **r02-lifecycle-delete-rule** — Declare a lifecycle management policy that deletes blobs after 365 days. Use `definition.actions.baseBlob.delete` with `daysAfterModificationGreaterThan: 365`. Target: about 10 minutes per rep, 3+ reps on different days.
