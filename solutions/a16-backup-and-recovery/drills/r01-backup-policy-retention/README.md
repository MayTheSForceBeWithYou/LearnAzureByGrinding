# a16-r01-backup-policy-retention `[DRILL]` (XS)

## Skill

On the given vault (`vaultName`), declare AzureIaasVM policy `policyName` with Daily schedule and **30**-day daily retention. `scheduleRunTimes` and `retentionTimes` must match. Instant restore 1–5 (default 2). Source: <https://learn.microsoft.com/azure/backup/backup-azure-vms-automation> (Configuring Instant restore snapshot retention).

## Rules

Fresh copy via `scripts/rep.ps1`. You may consult `az --help` and Microsoft Learn. No live Azure. No hints. No lab.

## Target

About 8 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
