# Notes

**Why it is correct.** One child `virtualNetworks/subnets` on the existing VNet, associated with the given empty NSG. The VNet and NSG are `existing` so this file does not also declare them.

**Numbers / SKUs.** Default prefix `10.0.2.0/24`. API `Microsoft.Network/virtualNetworks/subnets@2024-05-01`.

**Alternatives.** Declaring a whole VNet with inline `properties.subnets` would compile but is the other motion (e01). This drill is child-only.

**The usual mistake.** Declaring the same subnet both inline and as a child in one template, or omitting `networkSecurityGroup.id`.
