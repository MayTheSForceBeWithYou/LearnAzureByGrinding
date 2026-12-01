# Notes

**Why it is correct.** Both the VM and `disk-a12e04-data` are in zone 1. The attach is valid.

**Numbers / SKUs.** Zone 1 on both resources. Putting both in zone 2 would also pass; the tests require equality, not a specific zone.

**Alternatives.** A regional (non-zonal) disk and VM would also attach, but this exercise keeps zonal placement.

**The usual mistake.** Moving only the VM to zone 2 (or only the disk to zone 1 is the fix) — the defect is the mismatch, not "zone 2 is illegal."
