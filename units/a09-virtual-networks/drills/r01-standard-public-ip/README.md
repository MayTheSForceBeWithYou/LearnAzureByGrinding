# a09-r01-standard-public-ip `[DRILL]` (XS)

## Skill

Declare a static Standard IPv4 public IP with course tags. Public IPs in this course appear only here and in the A10 e03 lab.

Learn, verbatim: "On September 30, 2025, Basic SKU public IPs were retired." Source: <https://learn.microsoft.com/azure/virtual-network/ip-services/public-ip-basic-upgrade-guidance>. Standard allocation is static.

## Rules

Fresh copy via `scripts/rep.ps1`. You may consult `az --help` and Microsoft Learn. No live Azure. No hints.

## Target

About 8 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
