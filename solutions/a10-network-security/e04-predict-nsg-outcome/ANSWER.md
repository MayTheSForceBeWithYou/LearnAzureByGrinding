# a10-e04-predict-nsg-outcome

Inbound: subnet NSG first, then NIC NSG. Outbound: NIC NSG first, then subnet NSG. Both associations must allow. Defaults: 65000, 65001, 65500. Sources: <https://learn.microsoft.com/azure/virtual-network/network-security-group-how-it-works> and <https://learn.microsoft.com/azure/virtual-network/network-security-groups-overview> (Default security rules).

## Inbound 443 from VirtualNetwork to web NIC
**Allow.** Subnet `allow-https-to-web` (priority 200) matches first. The NIC NSG has no inbound custom rule; **AllowVnetInBound** (65000) also allows VirtualNetwork → VirtualNetwork.

## Inbound 443 from Internet to web NIC
**Deny.** Subnet `allow-https-to-web` is source `VirtualNetwork` only. **DenyAllInBound** (65500) matches. The NIC NSG is not reached once the subnet denies.

## Inbound 22 from VirtualNetwork to web NIC
**Allow.** No custom SSH rule. Subnet **AllowVnetInBound** (65000) matches, then NIC **AllowVnetInBound** (65000).

## Outbound 1433 from web NIC to db ASG
**Allow.** NIC `allow-sql-web-to-db` (priority 200) matches first. Subnet **AllowVnetOutBound** (65000) also allows VirtualNetwork → VirtualNetwork.

## Outbound 80 from web NIC to Internet
**Allow.** The SQL rule does not match (wrong port and destination). NIC **AllowInternetOutBound** (65001), then subnet **AllowInternetOutBound** (65001).

## Inbound 1433 from Internet to web NIC
**Deny.** No custom inbound 1433 from Internet. Subnet **DenyAllInBound** (65500).
