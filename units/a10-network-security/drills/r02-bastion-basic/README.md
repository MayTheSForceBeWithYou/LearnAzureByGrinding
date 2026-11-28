# a10-r02-bastion-basic `[DRILL]` (S)

## Skill

Attach a **Basic** SKU Bastion to a VNet: add `AzureBastionSubnet` (`/26` or larger) and a `bastionHosts` resource whose `ipConfigurations` use that subnet and the given Standard public IP.

The Developer SKU is free and has no public IP. Learn's Developer region list does not include East US (checked 2026-11-28; East US 2 is listed), and course labs use East US, so this drill stays Basic. Source: <https://learn.microsoft.com/azure/bastion/bastion-sku-comparison> (Regional availability). AzureBastionSubnet must be `/26` or larger; Basic/Standard need a Standard static public IP. Source: <https://learn.microsoft.com/azure/bastion/configuration-settings>.

## Rules

Fresh copy via `scripts/rep.ps1`. You may consult `az --help` and Microsoft Learn. No live Azure. No hints. Do not declare a `publicIPAddresses` resource; use `publicIpId`.

## Target

About 10 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
