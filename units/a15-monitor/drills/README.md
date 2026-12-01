# A15 Drills: Azure Monitor

These drills make diagnostic-setting category wiring and action-group receivers automatic. You will point selected categories at a workspace and attach a receiver to an action group until both edits are routine. These skills return in every diagnostic destination and alert path after this unit.

## How to use drills

Run `pwsh -File ../../../../scripts/rep.ps1 .` from a drill folder to copy the starter into a new timestamped `reps/` directory. Work in that copy. From the repository root, run `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>` to verify your work (`rep.ps1` prints this command). Repeat the drill on different days until you meet the target time and accuracy.

Drills have no hints. The starter fails its tests until you write the required code. If you get stuck, review the lesson, then start a fresh rep.

## Drills

1. **r01-diagnostic-setting-categories** — Set diagnostic setting categories to a Log Analytics workspace. Target: about 10 minutes per rep, 3+ reps on different days.

2. **r02-action-group-receiver** — Add a receiver to an action group. Target: about 10 minutes per rep, 3+ reps on different days.
