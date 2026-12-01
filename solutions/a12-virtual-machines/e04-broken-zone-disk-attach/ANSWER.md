# a12-e04-broken-zone-disk-attach

## What was wrong
`vm-a12e04-linux` was pinned to availability zone **1** while `disk-a12e04-data` was pinned to zone **2**. A zonal data disk cannot attach to a VM in a different zone.

## Mechanism
An availability zone is a physically separate datacenter (power, network, cooling) inside a region. A zonal managed disk lives in one zone. The VM's `zones` array and the disk's `zones` array must match, or the attach is rejected at deploy time. Sources: <https://learn.microsoft.com/azure/virtual-machines/availability#availability-zones>, <https://learn.microsoft.com/azure/templates/microsoft.compute/disks>.

## Which tool showed it
Pester `places the VM and its data disk in the same availability zone`. The starter compiled and was Security L1 clean; only the zone mismatch was wrong. No PSRule L1 rule fired on the defect.
