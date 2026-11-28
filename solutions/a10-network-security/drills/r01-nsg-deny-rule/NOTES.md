# Notes

**Why it is correct.** One child inbound Deny on the existing NSG at `rulePriority`, named `ruleName`. Internet → TCP 22 is the motion that overrides default AllowVnetInBound for SSH from the internet.

**Numbers / SKUs.** Default priority `400` (user range 100–4096; defaults are 65000/65001/65500). API `Microsoft.Network/networkSecurityGroups/securityRules@2024-05-01`.

**Alternatives.** `sourceAddressPrefix: '*'` would also deny, but `Internet` is the service tag the skill names.

**The usual mistake.** Putting the rule on a new NSG instead of the existing `nsgName`, or using Allow.
