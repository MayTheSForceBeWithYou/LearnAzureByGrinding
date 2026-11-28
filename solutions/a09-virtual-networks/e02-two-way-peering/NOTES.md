# Notes

**Why it is correct.** Two non-overlapping VNets, empty NSG + inline subnet on each, and a child peering on each side. `allowVirtualNetworkAccess: true`, `allowForwardedTraffic` present, `allowGatewayTransit` and `useRemoteGateways` false (no gateway in this file).

**Numbers / SKUs.** Hub `10.0.0.0/16`, spoke `10.1.0.0/16`. API `Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-05-01`.

**Alternatives.** `allowForwardedTraffic: false` also satisfies the tests (the property must be present). Gateway transit needs a hub VPN/ExpressRoute gateway and can be `useRemoteGateways` on only one spoke.

**The usual mistake.** Creating only one peering (stays `Initiated`) or overlapping prefixes (hard stop; e03).
