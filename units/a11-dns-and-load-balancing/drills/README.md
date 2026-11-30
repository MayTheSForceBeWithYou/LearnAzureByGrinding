# A11 Drills: DNS and load balancing

These drills make DNS record edits and Standard Load Balancer rule-plus-probe wiring automatic. You will add records to an existing zone and attach a load-balancing rule with a matching health probe until you can do both without hesitation. These skills return in public and private DNS work and in every Standard LB you declare after this unit.

## How to use drills

Run `pwsh -File ../../../../scripts/rep.ps1 .` from a drill folder to copy the starter into a new timestamped `reps/` directory. Work in that copy. From the repository root, run `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>` to verify your work (`rep.ps1` prints this command). Repeat the drill on different days until you meet the target time and accuracy.

Drills have no hints. The starter fails its tests until you write the required code. If you get stuck, review the lesson, then start a fresh rep.

## Drills

1. **r01-add-dns-record** — Add a DNS record to an existing zone. Target: about 10 minutes per rep, 3+ reps on different days.

2. **r02-lb-rule-and-probe** — Attach a load-balancing rule and health probe to a Standard load balancer. Align probe and backend ports unless the drill states otherwise. Target: about 10 minutes per rep, 3+ reps on different days.
