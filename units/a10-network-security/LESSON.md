# A10: Network security groups, Bastion, and private access

## Advance organizer

You have built VNets, peering, and UDRs. This unit teaches network security: NSG rules and priorities, ASG constraints, effective-rule evaluation order, service endpoints and storage VNet rules, private endpoints and private DNS, and Azure Bastion SKUs. After this unit you can write NSGs in Bicep, explain inbound versus outbound evaluation order, contrast service and private endpoints, and choose Bastion Basic for East US labs because Developer is not offered there.

You must already know: **A00**, **A01**, **A02**, **A03**, **A06** (storage accounts), and **A09** (virtual networks and routing).

After this unit you can:
- Declare NSG rules with priority 100–4096 (lower number wins) and name the default rules
- State inbound order (subnet NSG, then NIC NSG) and outbound order (NIC NSG, then subnet NSG)
- Explain ASG same-VNet constraints
- Contrast service endpoints with private endpoints and private DNS for blob
- Describe Bastion Developer, Basic, Standard, and Premium limits and East US availability
- Use the optional Bastion lab costs from SPEC 10.7 when a live VM is required

## Foundations

### Network security groups

An **NSG** filters inbound and outbound traffic for a subnet or NIC. Each rule has name, priority (100–4096), source and destination (IP, CIDR, service tag, or ASG), port, protocol, direction, and Allow or Deny. Lower priority numbers are processed first; the first match wins and stops evaluation inside that NSG.

```bicep
param location string = resourceGroup().location

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-jump'
  location: location
  properties: {
    securityRules: [
      {
        name: 'allow-rdp-from-mgmt'
        properties: {
          priority: 120
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: '10.50.0.0/24'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '3389'
        }
      }
    ]
  }
}
```

NSGs are stateful: an allowed outbound connection does not need a matching inbound rule for the return path. See <https://learn.microsoft.com/azure/virtual-network/network-security-groups-overview>.

### Default rules

Every NSG includes defaults you cannot delete (override with higher-priority custom rules):

**Inbound:** AllowVnetInBound (65000), AllowAzureLoadBalancerInBound (65001), DenyAllInBound (65500).

**Outbound:** AllowVnetOutBound (65000), AllowInternetOutBound (65001), DenyAllOutBound (65500).

Learn's default-rules table writes the inbound deny as `DenyAllInbound`, but the rule name on a deployed NSG is `DenyAllInBound` (capital B), matching what effective-rules APIs return. Use `AllowVnetInBound` and `AllowAzureLoadBalancerInBound` the same way: those are the names on a deployed NSG. VirtualNetwork, AzureLoadBalancer, and Internet here are service tags. Source: <https://learn.microsoft.com/azure/virtual-network/network-security-groups-overview#default-security-rules>.

### Processing order (subnet and NIC)

When both a subnet NSG and a NIC NSG exist:

- **Inbound:** "For inbound traffic, Azure first processes the rules in a network security group associated with a subnet if one exists. Azure then processes the rules in a network security group associated with the network interface if one exists."
- **Outbound:** "Azure evaluates the rules in any network security group associated with a network interface. Then, Azure processes the rules in any network security group associated with the subnet."

Source: <https://learn.microsoft.com/azure/virtual-network/network-security-group-how-it-works>. Both layers must allow the flow. Effective security rules and IP flow verify need a **running VM's NIC**; they name which rule decided. This lesson does not invent tool output.

### Application security groups

An **ASG** groups NICs by role so NSG rules can target the group instead of IP lists.

```bicep
param location string = resourceGroup().location

resource asgApp 'Microsoft.Network/applicationSecurityGroups@2024-05-01' = {
  name: 'lagb-asg-app'
  location: location
}
```

Constraints (verbatim): "All network interfaces assigned to an application security group must exist in the same virtual network that the first network interface assigned to the application security group is in." And: "If you specify an application security group as the source and destination in a network security group rule, the network interfaces in both application security groups must exist in the same virtual network." Source: <https://learn.microsoft.com/azure/virtual-network/application-security-groups#constraints>.

### Service endpoints and storage VNet rules

A **service endpoint** (`Microsoft.Storage` on a subnet) keeps traffic to Azure Storage on the backbone and presents the VNet identity to the service. DNS for the storage FQDN still resolves to public addresses. After the endpoint exists, add a **virtual network rule** on the storage account (`networkAcls.virtualNetworkRules`) and typically set `defaultAction` to Deny so only listed subnets reach the public endpoint. Until that rule exists, requests from the subnet get 403. See <https://learn.microsoft.com/azure/virtual-network/virtual-network-service-endpoints-overview> and <https://learn.microsoft.com/azure/storage/common/storage-network-security>.

Service endpoints are free. They do not remove the public endpoint by themselves; firewall rules do.

### Private endpoints and private DNS

A **private endpoint** is a NIC with a private IP in your VNet that maps to a PaaS resource (for blob storage, the `blob` subresource). Traffic stays on the backbone. Creating a private endpoint does not by itself disable public access; set the storage firewall or `publicNetworkAccess` yourself.

**Name resolution:** clients still use `account.blob.core.windows.net`. For private connectivity that FQDN must resolve to the private endpoint IP via the private DNS zone **`privatelink.blob.core.windows.net`**, linked to the VNet, with records for the endpoint. Without the zone link, clients keep resolving the public address. See <https://learn.microsoft.com/azure/private-link/private-endpoint-overview> and <https://learn.microsoft.com/azure/private-link/private-endpoint-dns>.

**Service endpoint vs private endpoint:** service endpoint is subnet-scoped, free, public DNS unchanged, public endpoint still there unless firewalled. Private endpoint is per resource, private IP, needs private DNS, can fully isolate with public access disabled, and bills (Private Link hourly + data).

### Azure Bastion SKUs

Bastion provides RDP/SSH to VMs over TLS without putting public IPs on the VMs. SKUs:

| SKU | Role | Limits |
|-----|------|--------|
| Developer | Free, shared | One VM at a time; no peering; portal only; **select regions only** |
| Basic | Dedicated, paid | AzureBastionSubnet `/26+`, Standard static PIP; two fixed instances; portal connections |
| Standard | Dedicated, paid | Host scaling, native client, shareable links, custom ports, file transfer |
| Premium | Dedicated, paid | Session recording; private-only (no PIP) option |

The SKU comparison page: "Bastion Developer is currently available in the following regions:" and lists Americas regions including **East US 2** and **Central US**, but **not East US**. Course labs use East US, so the graded drill is **Basic**, not Developer. Source: <https://learn.microsoft.com/azure/bastion/bastion-sku-comparison>. Configuration: AzureBastionSubnet `/26` or larger; Basic/Standard need a Standard static public IP. Source: <https://learn.microsoft.com/azure/bastion/configuration-settings>.

**Optional costly lab (A10 e03):** tagged CLI + PORTAL + LAB. Deploys Bastion Basic or Standard plus an optional test VM. SPEC 10.7 East US: Bastion Basic ~$0.19/hour + PIP $0.005/hour (~$142/month left up); Standard ~$0.29/hour + PIP (~$215/month); B1s Linux ~$0.0104/hour. **Bills while deployed** — tear down the same day with `lab-down`. Prefer that lab when A09 e06 or effective-NSG work needs a live NIC.

## Worked example: AllowVnetInBound covers peered VNets

Two VNets are peered and Connected on both sides. An NSG on a subnet in VNet A has only the default rules—no custom allow for SSH. A VM in the peered VNet B opens a TCP 22 connection to a VM in that subnet. The traffic is allowed.

That is the default **AllowVnetInBound** rule (priority 65000): source VirtualNetwork, destination VirtualNetwork, any port, Allow. The VirtualNetwork service tag is not "this VNet only." Learn defines it as: "The virtual network address space (all IP address ranges defined for the virtual network), all connected on-premises address spaces, peered virtual networks, virtual networks connected to a virtual network gateway, the virtual IP address of the host, and address prefixes used on user-defined routes. This tag might also contain default routes." Source: <https://learn.microsoft.com/azure/virtual-network/service-tags-overview>. Default rules are documented at <https://learn.microsoft.com/azure/virtual-network/network-security-groups-overview#default-security-rules>.

**The plausible wrong reading.** You might expect an NSG to deny everything inbound until you add a custom allow. That is not true. AllowVnetInBound already permits traffic among the VirtualNetwork tag's prefixes—including peered VNets—before DenyAllInBound at 65500. Internet-sourced inbound still needs an explicit allow (or it hits DenyAllInBound). To block peered SSH you must add a higher-priority Deny; you cannot rely on the empty custom-rule list alone.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| Subnet vs NIC order | Inbound: subnet then NIC. Outbound: NIC then subnet. Both must allow. |
| Priority numbers | 100 beats 200. Defaults sit at 65000+. |
| Service tag vs ASG | Tags are Microsoft-managed prefixes (VirtualNetwork, AzureMonitor, Internet). ASGs are your NIC groups in one VNet. |
| Service endpoint vs private endpoint | Backbone + public FQDN vs private IP + privatelink DNS; free vs billed; subnet vs resource. |
| Developer vs Basic Bastion | Developer free but not in East US; Basic dedicated with PIP and AzureBastionSubnet, bills hourly. |

## Official docs

These are reference, not the reading. The lesson is the reading; the links are where you go to confirm or go deeper.

- [Network security groups overview](https://learn.microsoft.com/azure/virtual-network/network-security-groups-overview)
- [Azure service tags](https://learn.microsoft.com/azure/virtual-network/service-tags-overview)
- [How network security groups filter traffic](https://learn.microsoft.com/azure/virtual-network/network-security-group-how-it-works)
- [Application security groups](https://learn.microsoft.com/azure/virtual-network/application-security-groups)
- [Virtual network service endpoints](https://learn.microsoft.com/azure/virtual-network/virtual-network-service-endpoints-overview)
- [Azure Storage network security](https://learn.microsoft.com/azure/storage/common/storage-network-security)
- [Private endpoint overview](https://learn.microsoft.com/azure/private-link/private-endpoint-overview)
- [Private endpoint DNS](https://learn.microsoft.com/azure/private-link/private-endpoint-dns)
- [Azure Bastion overview](https://learn.microsoft.com/azure/bastion/bastion-overview)
- [Bastion SKU comparison](https://learn.microsoft.com/azure/bastion/bastion-sku-comparison)
- [Bastion configuration settings](https://learn.microsoft.com/azure/bastion/configuration-settings)

## Check yourself

1. **Inbound packet hits a Deny on the subnet NSG. Is the NIC NSG evaluated?**
2. **Custom Allow at priority 120 and DenyAllInBound at 65500 both could match. Which wins?**
3. **Can an ASG hold NICs from two peered VNets?**
4. **After a Microsoft.Storage service endpoint on a subnet, must the storage FQDN change?**
5. **Why is the East US Bastion drill Basic instead of Developer?**

<details>
<summary>Answers</summary>

1. No. Inbound evaluates subnet NSG first; a Deny stops the flow before the NIC NSG runs.
2. The custom Allow at 120. Defaults are lowest priority so custom rules are evaluated first.
3. No. All NICs in an ASG must be in the same VNet as the first NIC added.
4. No. Service endpoints keep public DNS; private endpoints need privatelink zones for private IPs.
5. Developer is free but Learn's Developer region list does not include East US (East US 2 is listed). Course labs use East US, so the drill is Basic.

</details>

## Takeaways

- NSG priorities run 100–4096; first match wins. Defaults allow VNet and Load Balancer inbound, Internet outbound, and deny the rest.
- Inbound: subnet NSG then NIC NSG. Outbound: NIC then subnet. Effective rules and IP flow verify need a live NIC.
- ASGs are same-VNet only, including when one rule uses ASGs as both source and destination.
- Service endpoints plus storage VNet rules lock the public endpoint to subnets; private endpoints give a private IP and need `privatelink.blob.core.windows.net` for name resolution.
- Bastion Developer is free but not in East US; Basic/Standard bill while up (SPEC 10.7). Optional live Bastion+VM work sits in e03.

## Exercises

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-nsg-with-asgs | WRITE | S | Rules by role, not by IP |
| 2 | e02-shadowed-allow-rule | BUG | S | The allow that never fires |
| 3 | e03-evaluate-effective-security-rules | CLI, PORTAL, LAB | M | What does the NIC really allow? (Bastion Basic/Standard optional; ~$142–$215/mo + optional B1s if left up) |
| 4 | e04-predict-nsg-outcome | PREDICT | S | Allowed or denied? |
| 5 | e05-storage-service-endpoint | WRITE | S | Let only this subnet in |
| 6 | e06-private-endpoint-blob | WRITE | M | Reach blob over a private IP |

## Drills

| # | Folder | Skill |
|---|--------|-------|
| 1 | r01-nsg-deny-rule | Write an NSG rule that denies traffic |
| 2 | r02-bastion-basic | Declare Basic SKU Bastion with AzureBastionSubnet |
