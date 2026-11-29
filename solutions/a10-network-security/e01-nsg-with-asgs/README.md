# a10-e01-nsg-with-asgs `[WRITE]` (S)

## Goal

Write NSG rules by **role**, not by IP: a web ASG and a db ASG, then an NSG that allows 443 to the web group from the `VirtualNetwork` service tag and 1433 from the web group to the db group.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- Two `Microsoft.Network/applicationSecurityGroups` (web and db).
- One `Microsoft.Network/networkSecurityGroups` associated with a subnet on one `Microsoft.Network/virtualNetworks`.
- An inbound allow on TCP **443** whose destination is the web ASG and whose source is the `VirtualNetwork` service tag (not `*`, not `Internet`).
- An inbound (or inbound-to-db) allow on TCP **1433** whose source is the web ASG and whose destination is the db ASG.
- No inbound rule whose source is `*` / `Any` / `0.0.0.0/0`.
- Location from `location`. `tags: tags`. No PSRule suppression.

NICs whose ASGs appear as source **and** destination in one NSG rule must sit in the **same VNet**. Learn: "If you specify an application security group as the source and destination in a network security group rule, the network interfaces in both application security groups must exist in the same virtual network." Also: all NICs in one ASG must be in the VNet of the first NIC added to that group. Source: <https://learn.microsoft.com/azure/virtual-network/application-security-groups> (Constraints).

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

Two ASGs, one NSG with `securityRules`: 443 from `VirtualNetwork` to the web ASG (`destinationApplicationSecurityGroups`), 1433 from the web ASG to the db ASG (`sourceApplicationSecurityGroups` / `destinationApplicationSecurityGroups`). Associate the NSG on an inline subnet.

</details>
