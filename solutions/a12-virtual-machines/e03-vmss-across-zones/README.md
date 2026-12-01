# a12-e03-vmss-across-zones `[WRITE]` (S)

## Goal

Write a Virtual Machine Scale Set `vmss-a12e03-*` in **Flexible** orchestration mode, size `Standard_B1s`, instance count **2**, in availability zones **1** and **2**. Autoscale is not required.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.Compute/virtualMachineScaleSets` whose name starts with `vmss-a12e03-`.
- `properties.orchestrationMode` is `Flexible`. Orchestration mode is set at create time and cannot be changed later. Source: <https://learn.microsoft.com/azure/virtual-machine-scale-sets/virtual-machine-scale-sets-orchestration-modes>.
- `sku.name` is `Standard_B1s`. `sku.capacity` is **2**.
- Resource `zones` includes `'1'` and `'2'`. Flexible scale sets can spread instances across 1, 2, or 3 zones. Source: the same orchestration-modes page (High availability / Availability Zones).
- A VNet for the scale-set NICs. No public IP. No `Microsoft.Insights/autoscalesettings`.
- SSH-key auth from the `sshPublicKey` parameter. Apply `tags: tags`.
- Do not add a PSRule suppression.

Flexible orchestration is the recommended mode. It manages standard Azure IaaS VMs. Source: <https://learn.microsoft.com/azure/virtual-machine-scale-sets/virtual-machine-scale-sets-orchestration-modes#scale-sets-with-flexible-orchestration-recommended>.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

`Microsoft.Compute/virtualMachineScaleSets@2024-03-01`, name `vmss-a12e03-*`, `orchestrationMode: 'Flexible'`, `sku.name: 'Standard_B1s'`, `sku.capacity: 2`, `zones: ['1','2']`. Put NICs on a VNet/subnet. Omit autoscale.

</details>
