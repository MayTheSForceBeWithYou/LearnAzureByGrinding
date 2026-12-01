# a16-r02-vault-soft-delete-setting `[DRILL]` (XS)

## Skill

Declare Recovery Services vault `vaultName` (SKU RS0 / Standard) and child `backupconfig` named `vaultconfig` with `softDeleteFeatureState: 'Enabled'` and `softDeleteRetentionPeriodInDays: 14`. Soft delete defaults to 14 days (free); public regions cannot disable it. Source: <https://learn.microsoft.com/azure/backup/backup-azure-enhanced-soft-delete-about>. Vault SKU: <https://learn.microsoft.com/azure/templates/microsoft.recoveryservices/vaults>.

## Rules

Fresh copy via `scripts/rep.ps1`. You may consult `az --help` and Microsoft Learn. No live Azure. No hints. No lab.

## Target

About 8 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
