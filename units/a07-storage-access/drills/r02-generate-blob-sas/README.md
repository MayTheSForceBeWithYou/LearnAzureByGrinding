# a07-r02-generate-blob-sas `[DRILL]` (S)

## Skill

Mint a **read-only**, **HTTPS-only** blob SAS with an expiry. This is the motion A07 e04 used, with `--permissions r --https-only --expiry` pinned. Live practice uses the e04 lab.

## Rules

Fresh copy via `scripts/rep.ps1`. No live Azure. No hints. Call `Assert-LabContext -Scope Resource -LabEnv $LabEnv` before any `az` call. Use `az storage blob generate-sas` with `--permissions r`, `--https-only`, and `--expiry` (the function parameter). Do not pass `--as-user`. Command reference: <https://learn.microsoft.com/cli/azure/storage/blob#az-storage-blob-generate-sas>.

## Target

About 10 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
