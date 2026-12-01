# a15-r02-action-group-receiver `[DRILL]` (XS)

## Skill

Declare one `Microsoft.Insights/actionGroups` named `groupName` with `location: 'global'`, `properties.enabled: true`, `groupShortName` at most 12 characters, and one email receiver named `ops-email` whose `emailAddress` is the `emailAddress` parameter (`example.com` is the reserved documentation domain). Set `useCommonAlertSchema: true`. Bind the resource name and the email to those parameters.

Action groups are a global resource. Source: <https://learn.microsoft.com/azure/azure-monitor/alerts/action-groups> (email receiver; ARM `groupShortName` maximum 12 characters).

## Rules

Fresh copy via `scripts/rep.ps1`. You may consult `az --help` and Microsoft Learn. No live Azure. No hints. No lab.

## Target

About 8 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
