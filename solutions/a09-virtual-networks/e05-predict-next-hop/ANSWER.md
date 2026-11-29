# a09-e05-predict-next-hop

Fixtures are constructed (all-zero subscription IDs). See `fixtures/NOTE.md`. Longest-prefix match: <https://learn.microsoft.com/azure/virtual-network/virtual-networks-udr-overview> (How Azure selects a route).

## 10.1.0.20
**VnetLocal** via `10.1.0.0/24`. That prefix is longer than `10.1.0.0/16` and `0.0.0.0/0`. The UDR next hop happens to be this same address; as a *destination* it is still on-subnet.

## 10.1.4.9
**VnetLocal** via `10.1.0.0/16`. In the VNet, not in `10.1.0.0/24`.

## 10.2.0.15
**VNetPeering** via `10.2.0.0/16`. The effective-route row is Active. (The second fixture's `Initiated` peering is a separate question; this heading uses the route table.)

## 8.8.8.8
**VirtualAppliance** `10.1.0.20` via User `0.0.0.0/0`. The Default Internet `0.0.0.0/0` is **Invalid**.

## 168.63.129.16
**Internet** via `168.63.129.16/32`. That host route beats both `0.0.0.0/0` rows so the platform (DHCP, DNS, health probe) still reaches the VM when Internet is forced-tunneled.

## 172.16.9.4
**VirtualAppliance** `10.1.0.20` via User `0.0.0.0/0`. No more-specific prefix.

## Peering with Initiated on one side
**No.** `fixtures/peering-list.json` has `app-to-spoke` with `peeringState: Initiated`. Learn: the peering is not established until **both** sides are `Connected`. VM traffic does not flow across that peer. Source: <https://learn.microsoft.com/azure/virtual-network/virtual-network-manage-peering> (Requirements and constraints).
