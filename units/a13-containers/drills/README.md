# A13 Drills: Containers

These drills make ACI environment variables and Container Apps replica limits automatic. You will inject an env var into a container group and set min/max replicas on a container app until both edits are reflexive. These skills return in every ACI tweak and every Consumption scale rule you write after this unit.

## How to use drills

Run `pwsh -File ../../../../scripts/rep.ps1 .` from a drill folder to copy the starter into a new timestamped `reps/` directory. Work in that copy. From the repository root, run `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>` to verify your work (`rep.ps1` prints this command). Repeat the drill on different days until you meet the target time and accuracy.

Drills have no hints. The starter fails its tests until you write the required code. If you get stuck, review the lesson, then start a fresh rep.

## Drills

1. **r01-aci-environment-variable** — Add an environment variable to an ACI container. Target: about 10 minutes per rep, 3+ reps on different days.

2. **r02-container-app-replica-limits** — Set Container Apps minimum and maximum replica limits on a revision. Target: about 10 minutes per rep, 3+ reps on different days.
