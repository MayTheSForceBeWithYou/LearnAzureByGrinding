# Notes

**Why it is correct.** One route table with `disableBgpRoutePropagation: true` and a `0.0.0.0/0` route to `VirtualAppliance` at private `10.0.0.4`, associated with the `app` subnet. Empty NSG on the subnets. No VM.

**Numbers / SKUs.** VNet `10.0.0.0/16`, appliance subnet `10.0.0.0/24`, app `10.0.1.0/24`. Next hop `10.0.0.4` (RFC1918). API `Microsoft.Network/routeTables@2024-05-01`.

**Alternatives.** `nextHopType: Internet` would not force-tunnel. A VPN gateway hop is `VirtualNetworkGateway` and does not take `nextHopIpAddress`.

**The usual mistake.** A public next-hop IP, omitting `disableBgpRoutePropagation`, or expecting this template to enable IP forwarding on an appliance NIC (Learn requires that Azure NIC setting plus guest forwarding; this file has no VM).
