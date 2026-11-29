# a07-r01-storage-ip-allowlist `[DRILL]` (S)

## Skill

Author a storage account whose firewall denies unmatched public traffic and allows **two** `ipRules` from `allowedIps`. This is the motion A07 e01 used, with a second address.

## Rules

Fresh copy via `scripts/rep.ps1`. No live Azure. No hints. `lagb` name prefix (no hyphen). `allowSharedKeyAccess: false`, HTTPS, TLS 1.2, no public blobs. `networkAcls.defaultAction` is `Deny`. `ipRules` comes from the `allowedIps` parameter (two entries). `bypass` includes `AzureServices`. Bind `tags: tags`.

## Target

About 10 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
