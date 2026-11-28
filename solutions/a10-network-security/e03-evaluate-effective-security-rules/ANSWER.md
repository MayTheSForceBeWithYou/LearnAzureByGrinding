# a10-e03-evaluate-effective-security-rules

Fixtures are constructed (all-zero subscription IDs). See `fixtures/NOTE.md`. Do not treat them as live `az` output. Evaluation order: inbound subnet then NIC; outbound NIC then subnet. Source: <https://learn.microsoft.com/azure/virtual-network/network-security-group-how-it-works>.

## Effective security rules
The portal NIC blade lists every NSG associated with the NIC **and** its subnet, with default rules expanded. The constructed `fixtures/effective-nsg.json` shows NSG `lagb-nsg-subnet` associated with NIC `nic-web` and subnet `app`, and two inbound defaults: **AllowVnetInBound** (priority 65000, VirtualNetwork → VirtualNetwork, Allow) and **DenyAllInBound** (priority 65500, 0.0.0.0/0 → 0.0.0.0/0, Deny). CLI: `az network nic list-effective-nsg -g -n`. Reference: <https://learn.microsoft.com/cli/azure/network/nic#az-network-nic-list-effective-nsg>.

## IP flow verify
Network Watcher IP flow verify names the deciding rule for one 5-tuple (direction, protocol, local IP:port, remote IP:port). The constructed mock for inbound TCP to `10.40.1.4:443` from `10.40.1.20:50000` is **Allow** / **AllowVnetInBound**. CLI: `az network watcher test-ip-flow --direction --local --protocol --remote --vm -g`. Reference: <https://learn.microsoft.com/cli/azure/network/watcher#az-network-watcher-test-ip-flow>.
