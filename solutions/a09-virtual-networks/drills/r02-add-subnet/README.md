# a09-r02-add-subnet `[DRILL]` (XS)

## Skill

Add a subnet to a VNet that already exists, and associate the given empty NSG. Child-subnet syntax (`parent: vnet`) is the motion this drill repeats.

NSG **rules** are A10. Every NSG in this unit is empty: default rules only, no `securityRules`.

## Never both inline and child

Never declare the same subnet both inline (`properties.subnets` on the VNet) and as a child `Microsoft.Network/virtualNetworks/subnets` resource in one template. This drill uses the child resource only.

## Rules

Fresh copy via `scripts/rep.ps1`. You may consult `az --help` and Microsoft Learn. No live Azure. No hints.

## Target

About 8 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
