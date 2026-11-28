# a08-r01-share-snapshot `[DRILL]` (S)

## Skill

Take a file-share snapshot through ARM and list snapshots. `az storage share-rm` talks to the resource manager; it works with `allowSharedKeyAccess: false`.

## Rules

Fresh copy via `scripts/rep.ps1`. No live Azure. No hints. Call `Assert-LabContext -Scope Resource -LabEnv $LabEnv` before any `az` call. Snapshot with `az storage share-rm snapshot --name --storage-account --resource-group`. List with `az storage share-rm list --storage-account --resource-group --include-snapshot`. Command reference: <https://learn.microsoft.com/cli/azure/storage/share-rm#az-storage-share-rm-snapshot> and <https://learn.microsoft.com/cli/azure/storage/share-rm#az-storage-share-rm-list> (`--include-snapshot`).

## Target

About 10 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
