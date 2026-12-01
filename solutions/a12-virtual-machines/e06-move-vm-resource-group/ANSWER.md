# a12-e06-move-vm-resource-group

`main.bicep` is a neighbour. Scenario groups are `rg-a12e06-source` and `rg-a12e06-target`. Live lab groups use the `lagb-` prefix from lab-up.

## CLI move
`az resource move --destination-group rg-a12e06-target --ids` with the resource IDs of the **top-level** resources to move: the VM `vm-a12e06-*`, its NIC, and the managed OS disk. Child resources such as VM extensions move with the parent and cannot be listed on their own. Example shape from Learn: `az resource move --destination-group newgroup --ids $webapp $plan`. Source: <https://learn.microsoft.com/azure/azure-resource-manager/management/move-resource-group-and-subscription> (Use the Azure CLI). Optional validate-only: `az resource invoke-action --action validateMoveResources`.

## Portal move
In the portal, open **rg-a12e06-source**, select the VM (and the dependents the validation list includes), **Move** → **Move to another resource group**, pick `rg-a12e06-target`, wait for validation, acknowledge that resource IDs change, **Move**. The same **Move** button also lists **Move to another subscription** and **Move to a new region**. Source: the same page, section **Use the Azure portal**.

## What moves together
Same-subscription resource-group move: move the VM, NIC, and managed OS disk together. The VNet can stay in the source group; the NIC keeps its subnet reference. Child extensions travel with the VM. The DevTest Labs auto-shutdown schedule is a **separate** `Microsoft.DevTestLab/schedules` resource (not a child of the VM); include it in `--ids` or auto-shutdown stays in the source group pointing at a moved VM. Across **subscriptions**, the VM and every dependent resource must already be in one resource group and must be moved together; a VM in an existing VNet also requires that VNet and its dependents move. Availability-set VMs cannot be moved one at a time. ADE VMs must be deallocated for a resource-group move and encryption must be disabled for a subscription move (this neighbour has no ADE). Sources: <https://learn.microsoft.com/azure/azure-resource-manager/management/move-resource-group-and-subscription> (checklist item 10, cross-subscription scenario) and <https://learn.microsoft.com/azure/azure-resource-manager/management/move-limitations/virtual-machines-move-limitations>.

## Subscription versus region
A subscription change is still `az resource move` / portal **Move to another subscription**, with the extra dependent-resource rule above, and both subscriptions must be in the same Entra tenant. A **region** change is a different operation: Azure Resource Mover (validate dependencies, initial move, commit or discard). Portal **Move to a new region** opens Resource Mover; `az resource move` does not change region. Sources: <https://learn.microsoft.com/azure/azure-resource-manager/management/move-resource-group-and-subscription>, <https://learn.microsoft.com/azure/resource-mover/overview>.
