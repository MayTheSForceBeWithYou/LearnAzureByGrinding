# Notes

**Why it is correct.** `vm-a12e05-web` / `app` / `db` are zonal (zones 1 / 2 / 3) and are not members of `avail-a12e05`. A single-zone outage takes down only the VM in that zone. The availability set has 2 fault domains and 5 update domains but `virtualMachines` is empty, so none of these VMs share a set fault domain. `main.bicep` is unchanged.

**Numbers / SKUs.** `Standard_B1s`. Availability set `platformFaultDomainCount: 2`, `platformUpdateDomainCount: 5` (max 3 FD / 20 UD; immutable after create). Sources: <https://learn.microsoft.com/azure/virtual-machines/availability#availability-zones>, <https://learn.microsoft.com/azure/virtual-machines/availability-set-overview>.

**Alternatives.** Putting the three VMs in the availability set instead of zones would spread them across fault domains inside one datacenter, with no zone SLA. You cannot set both `zones` and `properties.availabilitySet` on one VM.

**The usual mistake.** Assuming unused `avail-a12e05` still assigns fault domains to the zonal VMs, or thinking a zone-1 outage takes down every VM in the region (regional VMs can be affected; these three are zonal).
