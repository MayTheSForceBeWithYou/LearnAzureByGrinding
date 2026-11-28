# A09: Virtual networks, peering, addresses, and routing

## Advance organizer

You have configured storage accounts and managed Entra identities. This unit teaches Azure virtual networks: VNets and subnets, peering (both directions, non-overlapping spaces), public IP SKUs, system routes versus user-defined routes, and how Azure picks a route. After this unit you can declare a VNet, explain why peering must exist on both sides and is non-transitive, add a UDR with a supported next-hop type, and name the Basic public IP retirement date.

You must already know: **A00** (Bicep language), **A01** (deployments and ARM), **A02** (cost control and tagging), and **A03** (resource organization).

After this unit you can:
- Declare a virtual network with a subnet and a chosen address space
- Explain that peering is created in both directions, address spaces must not overlap, and peering is not transitive
- Distinguish system routes from user-defined routes and list next-hop types
- Explain route selection: longest prefix match; when prefixes match, UDR then BGP then system—except preferred system routes for VNet, peering, and service endpoints
- Describe Standard public IPs and the Basic SKU retirement date
- Point to the A10 e03 lab when you need a live VM for effective-route checks

## Foundations

### Virtual networks and subnets

A **virtual network** (VNet) is an isolated address space for Azure resources. Every VNet has one or more CIDR blocks and one or more **subnets**. VMs, load balancers, and private endpoints sit in subnets, not directly on the VNet.

A09 associates only **empty NSGs** (default rules only, no custom `securityRules`) with subnets when the baseline expects one; custom rules belong in A10.

```bicep
param location string = resourceGroup().location

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'lagb-vnet-prod'
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.20.0.0/16'
      ]
    }
  }
}

resource subnet 'Microsoft.Network/virtualNetworks/subnets@2024-05-01' = {
  parent: vnet
  name: 'app-subnet'
  properties: {
    addressPrefix: '10.20.1.0/24'
  }
}
```

Azure reserves five addresses in each subnet (network, gateway, two DNS, broadcast). A `/24` therefore has 251 usable addresses. Subnets inside one VNet must not overlap. See <https://learn.microsoft.com/azure/virtual-network/virtual-networks-faq>.

### VNet peering

**VNet peering** connects two VNets so resources talk over private IPs on the Microsoft backbone. Peering within a region and **global** peering across regions both exist.

Peering is **not transitive**. The FAQ answers "If I peer VNetA to VNetB and I peer VNetB to VNetC, does that mean VNetA and VNetC are peered?" with: "No. Transitive peering is not supported. You must manually peer VNetA to VNetC." Source: <https://learn.microsoft.com/azure/virtual-network/virtual-networks-faq#if-i-peer-vneta-to-vnetb-and-i-peer-vnetb-to-vnetc-does-that-mean-vneta-and-vnetc-are-peered>.

You must create a peering **resource on each side**. The manage-peering page states: "Initiated: When you create the first peering, its status is Initiated." and "Connected: When you create the second peering, peering status becomes Connected for both peerings. The peering isn't successfully established until the peering status for both virtual network peerings is Connected." Source: <https://learn.microsoft.com/azure/virtual-network/virtual-network-manage-peering>.

**Address spaces must not overlap.** The same page: "The virtual networks you peer must have nonoverlapping IP address spaces." The FAQ: "No. You can't enable virtual network peering if address spaces overlap."

Peering properties include `allowVirtualNetworkAccess`, `allowForwardedTraffic`, `allowGatewayTransit`, and `useRemoteGateways`. The reverse peering is a separate resource; show and grade it in exercises, not as a paired snippet here.

### System routes and next-hop types

Azure creates **system routes** on every subnet. You cannot delete them; you can override some with custom routes. Default examples include the VNet address space (next hop Virtual network), `0.0.0.0/0` (Internet), and None routes for reserved prefixes. Those None prefixes are not only RFC 1918 (`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`); Learn's default table also lists `100.64.0.0/10` (RFC 6598), `127.0.0.0/8`, and other reserved ranges such as `157.59.0.0/16`, `104.147.0.0/16`, and `104.146.0.0/17`. Optional system routes appear for peering, gateways (BGP), and service endpoints. See <https://learn.microsoft.com/azure/virtual-network/virtual-networks-udr-overview>.

UDR next-hop types you can set (CLI/PowerShell names in parentheses where different):

| Next hop | Role |
|----------|------|
| VirtualNetworkGateway | Send traffic to the VNet's gateway when that gateway is a VPN gateway |
| VnetLocal (Virtual network) | Keep traffic inside the VNet |
| Internet | Send to the public internet |
| VirtualAppliance | Send to an NVA private IP (NIC must enable Azure IP forwarding; guest OS often must too) |
| None | Drop the traffic |

Learn states: "User-defined routes with next hop Virtual Network Gateway are supported only when the Virtual Network's gateway is a VPN gateway (and not ExpressRoute, RouteServer or Virtual WAN hub router)." Source: <https://learn.microsoft.com/azure/virtual-network/virtual-networks-udr-overview>. Azure does not let you create UDRs with next hop Virtual network peering or `VirtualNetworkServiceEndpoint`; those appear only when you enable peering or a service endpoint.

### How Azure selects a route

From the UDR overview, under **How Azure selects routes for traffic routing**: "When outbound traffic is sent from a subnet, Azure selects a route based on the destination IP address by using the longest prefix match algorithm." If multiple routes share the same address prefix: "If multiple routes contain the same address prefix, Azure selects the route type based on the following priority:" — in that order, user-defined route, then BGP route, then system route. The same section notes: "System routes for traffic related to virtual network, virtual network peerings, or virtual network service endpoints are preferred routes. They're preferred, even if BGP routes are more specific." Source: <https://learn.microsoft.com/azure/virtual-network/virtual-networks-udr-overview#how-azure-selects-routes-for-traffic-routing>.

Effective routes and next-hop lookups need a **running VM's NIC**. Tools such as `az network nic show-effective-route-table` and `az network watcher show-next-hop` report the selected next hop and prefix for that NIC; this lesson does not invent sample output. Live checks belong with the A10 e03 lab when a test VM is deployed.

### User-defined routes

A **route table** holds custom routes and associates with zero or more subnets (one table per subnet). Example with a non-default prefix and no subnet association:

```bicep
param location string = resourceGroup().location

resource routeTable 'Microsoft.Network/routeTables@2024-05-01' = {
  name: 'lagb-route-table-prod'
  location: location
  properties: {
    routes: [
      {
        name: 'route-to-onprem'
        properties: {
          addressPrefix: '192.168.40.0/24'
          nextHopType: 'VirtualNetworkGateway'
        }
      }
    ]
  }
}
```

Association is a subnet `routeTable.id` reference. For equal address prefixes, a UDR outranks a BGP route, which outranks an ordinary system route—but VNet, peering, and service-endpoint system routes stay preferred even when BGP is more specific, and a service-endpoint next hop cannot be overridden with a route table. For a VirtualAppliance hop: "Any network interface attached to a virtual machine that forwards network traffic to an address other than its own must have the Azure Enable IP forwarding option enabled for it." Source: <https://learn.microsoft.com/azure/virtual-network/virtual-networks-udr-overview>.

### Public IP addresses and Basic SKU retirement

Public IPs give inbound reachability and outbound without SNAT through another resource. **Basic SKU public IPs were retired on September 30, 2025.** The upgrade guidance states: "On September 30, 2025, Basic SKU public IPs were retired." Source: <https://learn.microsoft.com/azure/virtual-network/ip-services/public-ip-basic-upgrade-guidance>. New work uses **Standard** SKU with **Static** allocation. Standard is closed to inbound by default until an NSG allows traffic.

**Cost (SPEC 10.7 East US):** Standard static public IPv4 is $0.005/hour (~$3.65 per 730-hour month) and keeps billing until the IP resource is deleted. Prefer private-only topologies when the exercise does not require a public IP; tag and delete with `lab-down`.

## Worked example: Peering is not transitive

You have `vnet-hub` (`10.20.0.0/16`), `vnet-spoke-a` (`10.21.0.0/16`), and `vnet-spoke-b` (`10.22.0.0/16`). Hub is peered with each spoke (each pair Connected on both sides). A VM in spoke-a cannot reach a private IP in spoke-b.

That is expected: peerings are not transitive. The FAQ requires a manual peer between VNetA and VNetC, or you steer spoke-to-spoke traffic through a hub NVA with UDRs (next hop VirtualAppliance), IP forwarding on the appliance NIC, and guest OS forwarding. Peering alone does not create a transit path through the hub.

**The plausible wrong reading.** You might expect that because both spokes are Connected to the hub, spoke-to-spoke traffic flows automatically. It does not. Connectivity exists only for each peering pair unless you add routes and an appliance (or a direct peer).

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| One-way vs both directions | First peering is Initiated; both sides must be Connected before the peer works. |
| Overlap | Nonoverlapping address spaces only; overlapping ranges refuse peering. |
| Transitive vs hub-and-spoke | A–B and B–C does not give A–C. Spoke-to-spoke needs a direct peer or NVA + UDRs. |
| System vs UDR | Longest prefix match first. On the same prefix, preference is UDR, then BGP, then system—except system routes for the VNet, peerings, and service endpoints stay preferred even if BGP is more specific, and service-endpoint next hops cannot be overridden by a UDR. |
| None vs VirtualAppliance | None drops traffic. VirtualAppliance forwards to an NVA private IP. |
| Basic vs Standard public IP | Basic retired 2025-09-30. Standard is static, zone-capable, and secure-by-default for inbound. |

## Official docs

These are reference, not the reading. The lesson is the reading; the links are where you go to confirm or go deeper.

- [Virtual network overview](https://learn.microsoft.com/azure/virtual-network/virtual-networks-overview)
- [Virtual network peering](https://learn.microsoft.com/azure/virtual-network/virtual-network-peering-overview)
- [Create, change, or delete a virtual network peering](https://learn.microsoft.com/azure/virtual-network/virtual-network-manage-peering)
- [Virtual network FAQ](https://learn.microsoft.com/azure/virtual-network/virtual-networks-faq)
- [Virtual network traffic routing](https://learn.microsoft.com/azure/virtual-network/virtual-networks-udr-overview)
- [Upgrade Basic public IP to Standard SKU](https://learn.microsoft.com/azure/virtual-network/ip-services/public-ip-basic-upgrade-guidance)
- [Public IP addresses](https://learn.microsoft.com/azure/virtual-network/ip-services/public-ip-addresses)
- [Microsoft.Network/virtualNetworks](https://learn.microsoft.com/azure/templates/microsoft.network/virtualnetworks)
- [Microsoft.Network/routeTables](https://learn.microsoft.com/azure/templates/microsoft.network/routetables)

## Check yourself

1. **You create a peering from VNet A to VNet B only. Can VMs talk across the peer?**
2. **Hub peers with Spoke1 and Spoke2 (both directions Connected). Can Spoke1 reach Spoke2 without extra config?**
3. **A `/24` UDR and a `/16` system route both cover `10.21.5.100`. Which prefix wins?**
4. **Traffic must go to an NVA. Which next-hop type, and what Azure NIC setting is required?**
5. **What is the Basic public IP retirement date stated on Learn?**

<details>
<summary>Answers</summary>

1. No. Status stays Initiated until the reverse peering exists and both are Connected. FAQ: create links both ways.
2. No. Transitive peering is not supported; peer Spoke1 to Spoke2 or route via a hub appliance.
3. The `/24` UDR wins by longest prefix match.
4. VirtualAppliance, with Azure Enable IP forwarding on the NVA NIC (and usually forwarding in the guest OS).
5. September 30, 2025. Quote: "On September 30, 2025, Basic SKU public IPs were retired."

</details>

## Takeaways

- VNets hold address space and subnets; A09 uses empty NSGs on subnets when required, and leaves custom rules to A10.
- Peering needs both directions (Connected/Connected), nonoverlapping spaces, and is not transitive.
- System routes cover VNet, Internet, and reserved ranges; UDRs add VirtualAppliance, VirtualNetworkGateway, VnetLocal, Internet, or None.
- Selection is longest prefix match; on equal prefixes the order is UDR, then BGP, then system, except preferred system routes for VNet, peering, and service endpoints (those beat more-specific BGP; service-endpoint hops are not overridable by UDR).
- Basic public IPs retired 2025-09-30; Standard static IPs bill until deleted (SPEC 10.7 East US $0.005/hour).
- Effective routes and next hop need a live NIC; use the A10 e03 lab when you need a test VM.

## Exercises

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-vnet-with-subnets | WRITE | S | Carve a VNet into subnets |
| 2 | e02-two-way-peering | WRITE | S | Peer both directions |
| 3 | e03-overlapping-address-space | BUG | S | The peering that can't exist |
| 4 | e04-route-table-udr | WRITE | S | Send the internet through an appliance |
| 5 | e05-predict-next-hop | PREDICT | S | Where does this packet go? |
| 6 | e06-troubleshoot-connectivity | CLI | S | Why can't VM A reach VM B? (live path: A10 e03 lab) |

## Drills

| # | Folder | Skill |
|---|--------|-------|
| 1 | r01-standard-public-ip | Declare a Standard SKU public IP with static allocation |
| 2 | r02-add-subnet | Add a subnet |
