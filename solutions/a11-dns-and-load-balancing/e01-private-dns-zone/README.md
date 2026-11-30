# a11-e01-private-dns-zone `[WRITE]` (S)

## Goal

Write a private DNS zone `corp.lagb.internal`, link it to `vnet-a11e01-*` (`10.11.0.0/16`) with auto-registration off, and add A records `app01` and `db01` plus CNAME `web` → `app01.corp.lagb.internal`.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.Network/privateDnsZones` named `corp.lagb.internal` with `location: 'global'`.
- One `Microsoft.Network/virtualNetworks` whose name starts with `vnet-a11e01-` and whose address space is `10.11.0.0/16`.
- One `Microsoft.Network/privateDnsZones/virtualNetworkLinks` to that VNet with `registrationEnabled` **false**.
- A records `app01` and `db01` (`Microsoft.Network/privateDnsZones/A`).
- CNAME `web` whose target is `app01.corp.lagb.internal` (`Microsoft.Network/privateDnsZones/CNAME`).
- Location comes from `location` except the zone and its children (`global`). Apply `tags: tags` (course set: `course`, `unit`, `exercise`, `expires`, `owner`).
- Do not add a PSRule suppression.

Private DNS zones are global resources. Source: <https://learn.microsoft.com/azure/templates/microsoft.network/privatednszones>. A VNet resolves names in a private zone only when a virtual network link exists. Auto-registration (`registrationEnabled: true`) is a separate switch; this exercise grades it **off**. Source: <https://learn.microsoft.com/azure/dns/private-dns-virtual-network-links>.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

Zone `Microsoft.Network/privateDnsZones@2024-06-01` named `corp.lagb.internal`, `location: 'global'`, `tags: tags`. Child `virtualNetworkLinks` with `registrationEnabled: false` and `virtualNetwork.id` pointing at a VNet named `vnet-a11e01-*` (`10.11.0.0/16`). Child A records `app01` and `db01`. Child CNAME `web` → `app01.corp.lagb.internal`.

</details>
