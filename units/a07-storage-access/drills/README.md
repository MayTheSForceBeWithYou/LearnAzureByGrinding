# A07 Drills: Storage access

These drills make storage IP firewall configuration and user delegation SAS generation automatic. You will configure IP-based network restrictions and generate Entra-signed, keyless SAS tokens until you can do so without hesitation. These skills are production skills: network security and least-privilege access delegation are common administrator tasks.

## How to use drills

Run `pwsh -File ../../../../scripts/rep.ps1 .` from a drill folder to copy the starter into a new timestamped `reps/` directory. Work in that copy. From the repository root, run `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>` to verify your work (`rep.ps1` prints this command). Repeat the drill on different days until you meet the target time and accuracy.

Drills have no hints. The starter fails its tests until you write the required code. If you get stuck, review the lesson, then start a fresh rep.

## Drills

1. **r01-storage-ip-allowlist** — Declare a storage account with `defaultAction: 'Deny'` and two `ipRules` entries allowing specific IP addresses or ranges. Target: about 10 minutes per rep, 3+ reps on different days.

2. **r02-generate-blob-sas** — Generate a read-only, 1-hour, HTTPS-only user delegation SAS for a blob using `az storage blob generate-sas --as-user --auth-mode login` (Entra-signed, keyless). Target: about 10 minutes per rep, 3+ reps on different days.
