# Notes

**Why it is correct.** Flexible VMSS, B1s, capacity 2, zones 1 and 2. No autoscale resource.

**Numbers / SKUs.** `Standard_B1s`, two instances, `platformFaultDomainCount: 1` (max spreading, supported with Flexible + B-series). Source: <https://learn.microsoft.com/azure/virtual-machine-scale-sets/virtual-machine-scale-sets-orchestration-modes>.

**Alternatives.** Uniform orchestration would also create a scale set, but this exercise grades Flexible. Autoscale is optional and not graded.

**The usual mistake.** Leaving `orchestrationMode` at Uniform (the older default) or listing only one zone.
