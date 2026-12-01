# A14 Drills: App Service

These drills make HTTPS-only configuration and plan scale-out automatic. You will set `httpsOnly` on a web app and raise an App Service plan's capacity until both edits are routine. These skills return in every App Service hardening and scale change after this unit.

## How to use drills

Run `pwsh -File ../../../../scripts/rep.ps1 .` from a drill folder to copy the starter into a new timestamped `reps/` directory. Work in that copy. From the repository root, run `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>` to verify your work (`rep.ps1` prints this command). Repeat the drill on different days until you meet the target time and accuracy.

Drills have no hints. The starter fails its tests until you write the required code. If you get stuck, review the lesson, then start a fresh rep.

## Drills

1. **r01-app-service-https-only** — Set HTTPS-only on an App Service. Target: about 10 minutes per rep, 3+ reps on different days.

2. **r02-plan-scale-out-capacity** — Scale out an App Service plan by setting SKU capacity. Target: about 10 minutes per rep, 3+ reps on different days.
