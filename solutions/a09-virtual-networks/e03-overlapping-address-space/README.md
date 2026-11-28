# a09-e03-overlapping-address-space `[BUG]` (S)

## Goal

This template tries to peer two VNets that share an address space. Fix the prefixes so the peering can exist, keep both peering resources, and explain the defect in `ANSWER.md`.

NSG **rules** are A10. Every NSG in this unit is empty: default rules only, no `securityRules`.

## Constraints

- Keep two VNets, two empty NSGs, and **both** peering resources.
- Address spaces must not overlap. Learn: "The virtual networks you peer must have nonoverlapping IP address spaces." A peering stays `Initiated` on the first side until the second side exists; it is not `Connected` on both until then. Overlap is a separate hard stop: the peering cannot be created. Source: <https://learn.microsoft.com/azure/virtual-network/virtual-network-manage-peering> (Requirements and constraints).
- Do not add a PSRule suppression. The overlap is graded in Pester (no Azure.Pillar.Security.L1 rule fired on this template).
- `ANSWER.md` uses the headings below.

Required `ANSWER.md` headings (exact lines):

- `## What was wrong`
- `## Mechanism`
- `## Which tool showed it`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
