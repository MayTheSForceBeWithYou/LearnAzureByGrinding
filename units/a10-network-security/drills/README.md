# A10 Drills: Network security

These drills make network security group declaration and Azure Bastion deployment automatic. You will write NSG deny rules with priorities, sources, destinations, ports, and protocols, and declare Basic SKU Bastion with AzureBastionSubnet. These skills are production skills: NSGs and Bastion are core Azure network security tools.

## How to use drills

Run `pwsh -File ../../../../scripts/rep.ps1 .` from a drill folder to copy the starter into a new timestamped `reps/` directory. Work in that copy. From the repository root, run `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>` to verify your work (`rep.ps1` prints this command). Repeat the drill on different days until you meet the target time and accuracy.

Drills have no hints. The starter fails its tests until you write the required code. If you get stuck, review the lesson, then start a fresh rep.

## Drills

1. **r01-nsg-deny-rule** — Write an NSG rule that denies traffic based on priority, source, destination, port, and protocol. Target: about 10 minutes per rep, 3+ reps on different days.

2. **r02-bastion-basic** — Declare Basic SKU Bastion with AzureBastionSubnet (`/26` or larger) and a given Standard public IP id. Developer is free but not offered in East US (Learn lists East US 2, not East US); course labs use East US. Target: about 10 minutes per rep, 3+ reps on different days.
