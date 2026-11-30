# a11-r02-lb-rule-and-probe `[DRILL]` (XS)

## Skill

Declare **one** Standard `Microsoft.Network/loadBalancers` resource as a **fresh** definition (not a patch of an existing LB) with a TCP probe on port **5000** in `properties.probes` and a **5000 → 5000** TCP rule in `properties.loadBalancingRules` whose `probe.id` references that probe. Default name is `lbi-a11r02-drill`. Do **not** deploy this over e03's `lbi-a11e03-app`: a fresh definition would replace that LB's probes and rules.

Hint: [Load Balancer Bicep template](https://learn.microsoft.com/azure/templates/microsoft.network/loadbalancers) — `loadBalancers/probes` and `loadBalancers/loadBalancingRules` can't be deployed as standalone resources, so they go inside the load balancer.

## Rules

Fresh copy via `scripts/rep.ps1`. You may consult `az --help` and Microsoft Learn. No live Azure. No hints.

## Target

About 8 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
