# A09 Drills: Virtual networks

These drills make virtual network declaration and configuration automatic. You will declare Standard SKU public IPs, add subnets to existing VNets, and verify the compiled templates until you can do so without hesitation. These skills are production skills: virtual networks are the foundation of Azure networking.

## How to use drills

Run `pwsh -File ../../../../scripts/rep.ps1 .` from a drill folder to copy the starter into a new timestamped `reps/` directory. Work in that copy. From the repository root, run `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>` to verify your work (`rep.ps1` prints this command). Repeat the drill on different days until you meet the target time and accuracy.

Drills have no hints. The starter fails its tests until you write the required code. If you get stuck, review the lesson, then start a fresh rep.

## Drills

1. **r01-standard-public-ip** — Declare a Standard SKU public IP address with static allocation. Target: about 10 minutes per rep, 3+ reps on different days.

2. **r02-add-subnet** — Add a subnet to an existing VNet. A09 uses only empty NSGs (default rules only, no custom `securityRules`) attached to subnets because the baseline expects one; leave custom rules to A10. Target: about 10 minutes per rep, 3+ reps on different days.
