# a14-r01-app-service-https-only `[DRILL]` (XS)

## Skill

Set `httpsOnly` true and `minTlsVersion` 1.3 on a given app (`appName` / `planName`). Include `identity: { type: 'SystemAssigned' }` (`Azure.AppService.ManagedIdentity`).

TLS 1.3 is fully supported on App Service. Source: <https://learn.microsoft.com/azure/app-service/overview-tls> (TLS version support).

## Rules

Fresh copy via `scripts/rep.ps1`. You may consult `az --help` and Microsoft Learn. No live Azure. No hints. No lab.

## Target

About 8 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
