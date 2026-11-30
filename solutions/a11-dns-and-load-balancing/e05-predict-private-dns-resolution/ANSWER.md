# a11-e05-predict-private-dns-resolution

Fixtures are constructed (all-zero subscription IDs). See `fixtures/NOTE.md`. Do not treat them as live `az` output. A private zone is visible in a VNet **only** through a virtual network link. Peering does not share the zone. Auto-registration (`registrationEnabled`) is a separate switch from name resolution. Sources: <https://learn.microsoft.com/azure/dns/private-dns-virtual-network-links> and <https://learn.microsoft.com/azure/dns/private-dns-autoregistration>.

## api01.svc.lagb.internal from vnet-a11e05-hub
**Resolves to `10.51.1.4`.** Hub is linked to `svc.lagb.internal` (`link-hub`). The A record is in `fixtures/record-sets.json`.

## api01.svc.lagb.internal from vnet-a11e05-app
**Resolves to `10.51.1.4`.** App is linked to `svc.lagb.internal` (`link-app`, registration off). Resolution still works; auto-registration is not required to query the zone.

## api01.svc.lagb.internal from vnet-a11e05-ops
**Does not resolve.** Ops has no virtual network link to `svc.lagb.internal`. Hub↔app peering does not help ops.

## sql01.data.lagb.internal from vnet-a11e05-hub
**Does not resolve.** Hub is not linked to `data.lagb.internal`. Two-way peering with app does not share a private zone.

## sql01.data.lagb.internal from vnet-a11e05-app
**Resolves to `10.51.2.4`.** App is linked to `data.lagb.internal` (`link-app`). The A record is in `fixtures/record-sets.json`.

## sql01.data.lagb.internal from vnet-a11e05-ops
**Does not resolve.** Ops has no link to `data.lagb.internal`.

## Auto-registration
**Hub** registers VM NICs into **`svc.lagb.internal`** (`registrationEnabled: true` on `link-hub`). **App** registers VM NICs into **`data.lagb.internal`** (`registrationEnabled: true` on that zone's `link-app`). App's link to `svc.lagb.internal` is resolution-only. **Ops** registers nowhere. A VNet can have only **one** registration zone; it can have many resolution zones. A zone can have many registration VNets. Source: <https://learn.microsoft.com/azure/dns/private-dns-autoregistration>.
