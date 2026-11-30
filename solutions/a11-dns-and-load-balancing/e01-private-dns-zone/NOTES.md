# Notes

**Why it is correct.** Private zone `corp.lagb.internal` at `location: 'global'`, one VNet link to `vnet-a11e01-corp` (`10.11.0.0/16`) with `registrationEnabled: false` (resolution only), A records `app01` / `db01`, and CNAME `web` → `app01.corp.lagb.internal`. Empty NSG on the subnet. `tags: tags`. Sources: <https://learn.microsoft.com/azure/templates/microsoft.network/privatednszones> and <https://learn.microsoft.com/azure/dns/private-dns-virtual-network-links>.

**Numbers / SKUs.** Zone API `Microsoft.Network/privateDnsZones@2024-06-01`. VNet `10.11.0.0/16`. Auto-registration is a separate switch from name resolution; a VNet can have only **one** registration zone. Source: <https://learn.microsoft.com/azure/dns/private-dns-autoregistration>.

**Alternatives.** `registrationEnabled: true` would make this VNet a registration network (VM NIC A records auto-created). That is a different exercise.

**The usual mistake.** Zone location `eastus` (or the `location` param), omitting the VNet link, or turning auto-registration on.
