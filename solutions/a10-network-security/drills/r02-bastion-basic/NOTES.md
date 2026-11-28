# Notes

**Why it is correct.** Child `AzureBastionSubnet` (`/26`) plus a Basic `bastionHosts` whose `ipConfigurations` use that subnet and the given `publicIpId`. No `publicIPAddresses` resource. `tags: tags` on the host.

**Numbers / SKUs.** `sku.name: Basic`. Prefix default `10.0.1.0/26`. AzureBastionSubnet must be `/26` or larger. Developer is not used: Learn's Developer region list does not include East US (checked 2026-11-28). Sources: <https://learn.microsoft.com/azure/bastion/configuration-settings> and <https://learn.microsoft.com/azure/bastion/bastion-sku-comparison>.

**Alternatives.** Standard SKU is the A10 e03 lab default-or-Standard choice, not this drill. Developer needs no PIP and no AzureBastionSubnet, and is not in East US.

**The usual mistake.** Declaring a PIP in this file, naming the subnet anything other than `AzureBastionSubnet`, or using a `/27`.
