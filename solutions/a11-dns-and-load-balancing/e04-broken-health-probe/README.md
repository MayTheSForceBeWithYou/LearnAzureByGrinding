# a11-e04-broken-health-probe `[BUG]` (S)

## Goal

The health probe is aimed at the wrong port. Fix it so the probe matches the rule's backend port **443**, and explain the defect in `ANSWER.md`.

## Constraints

- Keep the Standard internal load balancer, the 443 load-balancing rule, and a probe.
- The probe port must equal the rule's `backendPort` (443). A probe on **8443** while the backends listen on **443** marks every member unhealthy; the rule never forwards.
- Learn: "The health probe is used to determine which backend pool members are healthy." The probe protocol, port, and path must reach the application the rule forwards to. Source: <https://learn.microsoft.com/azure/load-balancer/load-balancer-custom-probe-overview>.
- Graded in Pester. Do not add a PSRule suppression.
- `ANSWER.md` uses the headings below.

Required `ANSWER.md` headings (exact lines):

- `## What was wrong`
- `## Mechanism`
- `## Which tool showed it`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
