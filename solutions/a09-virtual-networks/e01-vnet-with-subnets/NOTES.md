# Notes

**Why it is correct.** One `/16` VNet, two subnets in `properties.subnets` (not child resources), each tied to an empty NSG, `tags: tags`. NSG rules wait until A10.

**Numbers / SKUs.** Address space `10.0.0.0/16`, subnets `10.0.0.0/24` and `10.0.1.0/24`. API `Microsoft.Network/virtualNetworks@2024-05-01`.

**Alternatives.** Child subnet resources are the Bicep-scenarios recommendation and are drilled in r02; this exercise grades the inline shape ARM deployment-modes still documents.

**The usual mistake.** Adding `securityRules` (A10), declaring child `virtualNetworks/subnets` as well as inline entries, or hard-coding `location: 'eastus'`.
