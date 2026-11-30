# Notes

**Why it is correct.** Six-name predictions against the shipped neighbour and constructed fixtures: `svc.lagb.internal` is linked to hub (registration on) and app (registration off); `data.lagb.internal` is linked to app only (registration on); ops has no links. Peering hub↔app does not share either zone. `main.bicep` is unchanged.

**Numbers / SKUs.** `api01` → `10.51.1.4`; `sql01` → `10.51.2.4`. Zone location `global`. One registration zone per VNet.

**Alternatives.** Live `nslookup` from a VM is the same question against a running NIC; this exercise is offline.

**The usual mistake.** Treating peering as DNS sharing, or assuming `registrationEnabled: false` means the VNet cannot *query* the zone (it still can; it just does not auto-create VM A records).
