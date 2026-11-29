# Notes

**Why it is correct.** Web and db ASGs, one NSG: inbound 443 from `VirtualNetwork` to the web ASG, inbound 1433 from the web ASG to the db ASG. NSG on the inline subnet. No inbound `*` / `Any` / `0.0.0.0/0` source. `tags: tags`.

**Numbers / SKUs.** Priorities 200 and 210. VNet `10.40.0.0/16`. API `@2024-05-01`.

**Alternatives.** The 1433 rule can be inbound-to-db (this file) or outbound-from-web; tests only require the port, Allow, and ASG arrays.

**The usual mistake.** Source `*` on 443 (fails the star check and is the wrong service tag), or putting the two ASGs in different VNets (Learn constraint).
