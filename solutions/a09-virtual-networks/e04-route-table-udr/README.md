# a09-e04-route-table-udr `[WRITE]` (S)

## Goal

Send Internet-bound traffic from one subnet through a virtual appliance: a route table with `0.0.0.0/0` to `VirtualAppliance`, associated with that subnet.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.Network/routeTables` with `disableBgpRoutePropagation` set, and a route whose address prefix is `0.0.0.0/0`, `nextHopType` is `VirtualAppliance`, and `nextHopIpAddress` is a **private** IP in the VNet (the appliance's NIC, not a public IP).
- One `Microsoft.Network/virtualNetworks` with at least one inline subnet. Associate the route table with **one** of those subnets (`properties.routeTable`). Empty NSGs on the subnets. NSG **rules** are A10. Every NSG in this unit is empty: default rules only, no `securityRules`.
- Do not deploy a VM. The next-hop IP is an address you choose; this file does not need an appliance resource.
- Location from `location`. `tags: tags`. No PSRule suppression.

The appliance NIC needs **IP forwarding enabled** (the Azure NIC setting) **and** forwarding enabled in the guest OS, or packets stop at the appliance. Learn: "Any network interface attached to a virtual machine that forwards network traffic to an address other than its own must have the Azure Enable IP forwarding option enabled for it." And: "Enable IP forwarding is an Azure setting. You might need to enable IP forwarding within the virtual machine's operating system." Sources: <https://learn.microsoft.com/azure/virtual-network/virtual-networks-udr-overview> (Custom routes / Virtual appliance) and <https://learn.microsoft.com/azure/virtual-network/virtual-network-network-interface> (Enable or disable IP forwarding). That is a statement only; this template does not turn the setting on.

The portal label **Propagate gateway routes** is the inverse of `disableBgpRoutePropagation`. Learn: if you do not want on-premises routes on NICs in the subnet, "set Virtual network gateway route propagation to **Disabled**." Disabled in the portal means `disableBgpRoutePropagation: true`. Source: <https://learn.microsoft.com/azure/virtual-network/manage-route-table> (Create a route table).

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

`Microsoft.Network/routeTables@2024-05-01` with `disableBgpRoutePropagation: true` and a `routes` entry `0.0.0.0/0` / `VirtualAppliance` / a 10.x next hop. On one inline subnet, set `routeTable.id` to that table.

</details>
