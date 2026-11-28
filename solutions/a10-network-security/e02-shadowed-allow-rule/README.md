# a10-e02-shadowed-allow-rule `[BUG]` (S)

## Goal

The intended HTTPS allow never fires. Fix the rule order (or the conflicting deny) so 443 from `VirtualNetwork` is allowed, and explain the defect in `ANSWER.md`.

## Constraints

- Keep an NSG associated with a subnet. Do not switch the allow's source to `*`.
- Learn: "Rules are processed in priority order, with lower numbers processed before higher numbers because lower numbers have higher priority. Once traffic matches a rule, processing stops." Source: <https://learn.microsoft.com/azure/virtual-network/network-security-groups-overview> (Security rules).
- Graded in Pester. No Azure.Pillar.Security.L1 rule fired on this template (`Azure.NSG.AnyInboundSource` is Security-pillar but is **not** labelled L1 in PSRule.Rules.Azure 1.47.0, and these sources are `VirtualNetwork` anyway).
- `ANSWER.md` uses the headings below.

Required `ANSWER.md` headings (exact lines):

- `## What was wrong`
- `## Mechanism`
- `## Which tool showed it`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
