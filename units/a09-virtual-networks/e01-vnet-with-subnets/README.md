# a09-e01-vnet-with-subnets `[WRITE]` (S)

## Goal

Carve one `/16` virtual network into two subnets declared **inline** on the VNet (`properties.subnets`), each associated with an empty NSG.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.Network/virtualNetworks` whose address space is a single `/16`.
- Two subnets live in `properties.subnets` on that VNet. Do **not** declare them as child `Microsoft.Network/virtualNetworks/subnets` resources.
- Two `Microsoft.Network/networkSecurityGroups`. Each subnet's `networkSecurityGroup` points at one of them. Leave the groups empty: no `securityRules`. NSG **rules** are A10. Every NSG in this unit is empty: default rules only, no `securityRules`.
- Location comes from `location`. Apply `tags: tags` (course set: `course`, `unit`, `exercise`, `expires`, `owner`).
- Do not add a PSRule suppression.

Two Learn pages disagree on the current API; quote each as written, do not blend them.

ARM deployment modes (Incremental mode, the subnets warning), verbatim: "For subnets, specify the values through the `subnets` property on the Microsoft.Network/virtualNetworks resource. Don't define the values through the child resource Microsoft.Network/virtualNetworks/subnets. As long as the subnets are defined on the virtual network, you can redeploy the virtual network and not lose the subnets." Source: <https://learn.microsoft.com/azure/azure-resource-manager/templates/deployment-modes>.

Bicep virtual-network scenarios, verbatim: "Subnets should always be managed as child resources, and the subnets property should never be defined within the virtual network resource." And: "The Azure Virtual Network API is updated to allow modifications to virtual networks without requiring the inclusion of the subnet property in PUT requests. Previously, omitting the subnet property would result in the deletion of existing subnets. With the new behavior, if the subnet property isn't included in a PUT request, the existing subnets remain unchanged. Explicitly setting the subnet property to an empty value deletes all existing subnets, while providing specific subnet configurations creates or updates subnets accordingly." Source: <https://learn.microsoft.com/azure/azure-resource-manager/bicep/scenarios-virtual-networks>.

This exercise grades the inline `properties.subnets` shape.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

Two empty NSGs, then one VNet (`Microsoft.Network/virtualNetworks@2024-05-01`) with `addressPrefixes: ['10.x.0.0/16']` and `properties.subnets` holding two entries, each with `networkSecurityGroup.id` set to an NSG. `tags: tags`.

</details>
