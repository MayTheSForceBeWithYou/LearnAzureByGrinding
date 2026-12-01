# Notes

**Why it is correct.** Same-subscription RG move uses `az resource move` / portal Move to another resource group with the VM, NIC, and OS disk. The VNet can stay. The DevTest Labs auto-shutdown schedule is a separate resource, not a VM child — include it in `--ids`. Subscription move needs dependents in one group (and the VNet if the VM is in one). Region move is Azure Resource Mover, not `az resource move`. `main.bicep` is unchanged.

**Numbers / SKUs.** Neighbour and lab VM `Standard_B1s`, no public IP, auto-shutdown 1900 Pacific Standard Time. Live lab groups are `lagb-a12-e06-move-vm-resource-group` and `-tgt`.

**Alternatives.** `Move-AzResource` is the PowerShell equivalent of `az resource move`. Resource Mover is required for region.

**The usual mistake.** Using `az resource move` for a region change, or omitting the NIC/OS disk from `--ids`, or forgetting that cross-subscription moves also require the VNet.
