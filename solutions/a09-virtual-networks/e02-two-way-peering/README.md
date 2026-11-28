# a09-e02-two-way-peering `[WRITE]` (S)

## Goal

Peer two virtual networks in **both** directions so the peering can reach `Connected`.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- Two `Microsoft.Network/virtualNetworks` with **non-overlapping** address spaces. Each VNet has at least one subnet declared inline and associated with an empty NSG. NSG **rules** are A10. Every NSG in this unit is empty: default rules only, no `securityRules`.
- Two `Microsoft.Network/virtualNetworks/virtualNetworkPeerings` (one on each VNet, each `remoteVirtualNetwork` pointing at the other).
- `allowVirtualNetworkAccess` is true on both (the default that lets VMs talk across the peer).
- `allowForwardedTraffic` is set on both (true or false is a choice; the property must be present). Learn's peering blade labels this **Allow the peered virtual network to receive forwarded traffic**. It does not create an NVA or a UDR; it only permits traffic that another network forwarded. Source: <https://learn.microsoft.com/azure/virtual-network/virtual-network-manage-peering> (Create a virtual network peering, remote/local peering settings).
- `allowGatewayTransit` and `useRemoteGateways` stay **false**. There is no gateway in this template. Gateway transit is how a spoke uses a hub VPN/ExpressRoute gateway; `useRemoteGateways` needs that gateway and can be set on only one side. Source: same manage-peering page, gateway/route-server bullets.
- A peering is not up until **both** sides exist. Learn: "Initiated: When you create the first peering, its status is Initiated." "Connected: When you create the second peering, peering status becomes Connected for both peerings. The peering isn't successfully established until the peering status for both virtual network peerings is Connected." Address spaces must not overlap. Source: <https://learn.microsoft.com/azure/virtual-network/virtual-network-manage-peering> (Requirements and constraints).
- Location from `location`. `tags: tags`. No PSRule suppression.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

Two VNets, two empty NSGs, two child `virtualNetworkPeerings`. Each peering sets `allowVirtualNetworkAccess: true`, `allowForwardedTraffic` (pick true), `allowGatewayTransit: false`, `useRemoteGateways: false`, and `remoteVirtualNetwork.id`.

</details>
