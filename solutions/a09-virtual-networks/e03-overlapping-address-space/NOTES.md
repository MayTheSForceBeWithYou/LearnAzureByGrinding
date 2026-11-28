# Notes

**Why it is correct.** Spoke address space moved from `10.0.0.0/16` to `10.1.0.0/16` (subnet `10.1.0.0/24`) so the two VNets no longer overlap. Both peerings stay.

**Numbers / SKUs.** Hub `10.0.0.0/16`, spoke `10.1.0.0/16`.

**Alternatives.** Any non-overlapping pair works (`10.2.0.0/16`, `192.168.0.0/16`). Do not drop a peering to "fix" overlap.

**The usual mistake.** Changing only the subnet prefix while leaving both VNets on `10.0.0.0/16`. Overlap is a Pester check, not an L1 rule; do not add a PSRule suppression.
