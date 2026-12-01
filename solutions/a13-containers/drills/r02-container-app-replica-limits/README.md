# a13-r02-container-app-replica-limits `[DRILL]` (XS)

## Skill

Set `minReplicas` **1** and `maxReplicas` **3** on a Container App in a given Consumption environment. Give the app `identity.type: 'SystemAssigned'`. The motion comes back whenever you pin a replica floor so the app cannot scale to zero, without opening a Dedicated profile.

## Rules

Fresh copy via `scripts/rep.ps1`. You may consult `az --help` and Microsoft Learn. No live Azure. No hints.

## Target

About 8 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
