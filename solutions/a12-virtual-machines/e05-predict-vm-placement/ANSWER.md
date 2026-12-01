# a12-e05-predict-vm-placement

Fixtures are constructed (all-zero subscription IDs). See `fixtures/NOTE.md`. Do not treat them as live `az` output.

Availability zones are physically separate datacenters. A VM deployed into a zone is unavailable if that zone fails; VMs in the other zones keep running. Source: <https://learn.microsoft.com/azure/virtual-machines/availability#availability-zones>.

An availability set assigns member VMs to fault domains (shared power and network switch) and update domains. `avail-a12e05` is configured with 2 fault domains and 5 update domains. Source: <https://learn.microsoft.com/azure/virtual-machines/availability-set-overview>.

## Zone 1 outage survivors
**`vm-a12e05-app` and `vm-a12e05-db` survive. `vm-a12e05-web` is down.** Web is the only VM in zone 1 (`main.bicep` `zones: ['1']` and `fixtures/vm-list.json`).

## Zone 2 outage survivors
**`vm-a12e05-web` and `vm-a12e05-db` survive. `vm-a12e05-app` is down.** App is in zone 2.

## Zone 3 outage survivors
**`vm-a12e05-web` and `vm-a12e05-app` survive. `vm-a12e05-db` is down.** Db is in zone 3.

## Shared fault domain
**None of these three VMs share a fault domain through `avail-a12e05`.** Fault domains are assigned to VMs that are *members* of an availability set. `fixtures/availability-set.json` has `"virtualMachines": []`. None of the VMs set `properties.availabilitySet`. They also sit in three different zones, so they do not share a zone either.

Two VMs in the same availability set *can* share a fault domain in some deploy orders (stop/deallocate between deploys). That does not apply here because nothing is in the set. Source: <https://learn.microsoft.com/azure/virtual-machines/availability-set-overview#shared-fault-domains>.

## Availability set versus zones
**These VMs used availability zones, not the availability set.** Each VM has a `zones` value and `availabilitySet` is null. A VM is deployed to a zone *or* into an availability set, not both (`zones` vs `properties.availabilitySet` on `Microsoft.Compute/virtualMachines`: <https://learn.microsoft.com/azure/templates/microsoft.compute/virtualmachines>). `avail-a12e05` is unused capacity (2 FD / 5 UD) sitting next to zonal VMs. Availability sets still matter in regions without zones and give lower VM-to-VM latency; zones give datacenter isolation. Source: <https://learn.microsoft.com/azure/virtual-machines/availability-set-overview>.
