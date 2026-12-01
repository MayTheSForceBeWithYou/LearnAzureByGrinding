# A16 Drills: Backup and Site Recovery

These drills make backup policy retention edits and vault soft-delete settings automatic. You will set retention fields on a policy and configure soft-delete on a vault until both edits are routine. These skills return whenever you protect a workload or tear a vault down after this unit.

## How to use drills

Run `pwsh -File ../../../../scripts/rep.ps1 .` from a drill folder to copy the starter into a new timestamped `reps/` directory. Work in that copy. From the repository root, run `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>` to verify your work (`rep.ps1` prints this command). Repeat the drill on different days until you meet the target time and accuracy.

Drills have no hints. The starter fails its tests until you write the required code. If you get stuck, review the lesson, then start a fresh rep.

## Drills

1. **r01-backup-policy-retention** — Set backup policy retention fields. Target: about 10 minutes per rep, 3+ reps on different days.

2. **r02-vault-soft-delete-setting** — Configure vault soft-delete setting. Target: about 10 minutes per rep, 3+ reps on different days.
