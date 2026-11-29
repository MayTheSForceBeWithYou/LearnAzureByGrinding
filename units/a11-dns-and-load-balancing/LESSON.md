# A11: Azure DNS and load balancing

## Advance organizer

You have built VNets, peering, NSGs, and private endpoints. This unit teaches Azure DNS (public and private zones, record sets, TTL, links and autoregistration) and Standard Load Balancer (frontends, pools, probes, rules, distribution, NAT and outbound SNAT). After this unit you can declare zones and load balancers in Bicep, explain why a record change can lag behind the portal, name the Basic Load Balancer retirement date, and point at the metrics that diagnose probe-down versus no-traffic without inventing tool output.

You must already know: **A00**, **A01**, **A02**, **A09** (VNets, peering, routing), and **A10** (NSGs, Bastion, private access).

After this unit you can:
- Contrast public and private DNS zones, and state what NS and SOA at the apex mean
- Create a public zone without registrar delegation, and say what delegation actually does
- Link a private zone to a VNet, enable or skip autoregistration, and name its limits
- Name Azure-provided DNS at `168.63.129.16` and why NSGs must allow `AzureLoadBalancer`
- Declare a Standard load balancer with frontend, backend pool, probe, and rule
- Distinguish distribution modes, inbound NAT, and outbound SNAT rules
- Use Health Probe Status and Data Path Availability metrics when a probe or rule fails

## Foundations

### Public DNS zones, record sets, TTL, NS, and SOA

A **public DNS zone** hosts internet-facing records for a domain. Azure DNS does not sell domains; you create the zone and manage records with Azure credentials. Learn states: "You do not have to own a domain name to create a DNS zone with that domain name in Azure DNS. However, you do need to own the domain to configure the Azure DNS name servers as the correct name servers for the domain name with the domain name registrar." Source: <https://learn.microsoft.com/azure/dns/dns-zones-records>.

**Delegation** is the registrar step that points the parent zone's NS records at Azure's name servers so the public internet uses your Azure zone. Creating the zone alone does not publish it to the world. The host-your-domain tutorial: "After the DNS zone is created, you must update the parent domain with the Azure DNS name servers by registering the domain with a domain registrar." Source: <https://learn.microsoft.com/azure/dns/dns-delegate-domain-azure-dns>. Labs may create a zone and practice records without delegation.

Azure manages records as **record sets** (same name and type). "The time to live, or TTL, specifies how long clients cache each record before querying it again." And: "In Azure DNS, the TTL gets specified for the record set, not for each record, so the same value is used for all records within that record set." Source: <https://learn.microsoft.com/azure/dns/dns-zones-records>. The apex always gets automatic **NS** and **SOA** record sets: "The NS record set at the zone apex (name '@') gets created automatically with each DNS zone" and "A SOA record set gets created automatically at the apex of each zone (name = '@'), and gets deleted automatically when the zone gets deleted." Same page.

```bicep
resource zone 'Microsoft.Network/dnsZones@2018-05-01' = {
  name: 'ops.grinding.lab'
  location: 'global'
}

resource apiA 'Microsoft.Network/dnsZones/A@2018-05-01' = {
  parent: zone
  name: 'api'
  properties: {
    TTL: 900
    ARecords: [
      {
        ipv4Address: '203.0.113.10'
      }
    ]
  }
}
```

**Cost (SPEC 10.7):** public DNS is about $0.50/zone/month (daily-prorated; ~$0.02 for a one-day lab) plus query fees that are usually pennies. **Bills while the zone exists** — delete when done.

### Private DNS zones, links, and autoregistration

A **private DNS zone** resolves only inside linked virtual networks. "To resolve the records of a private DNS zone from your virtual network, you must link the virtual network with the zone." Source: <https://learn.microsoft.com/azure/dns/private-dns-overview>. A link with autoregistration is a **registration** link; without it, the VNet is **resolution-only**. "A private DNS zone can have multiple registration virtual networks. However, every virtual network can only have one registration zone associated with it." Source: <https://learn.microsoft.com/azure/dns/private-dns-virtual-network-links>. Autoregistration creates A records for VMs: "For each virtual machine, an address (A) record is created." Limits: "A specific virtual network can be linked to only one private DNS zone when automatic registration is enabled. You can, however, link multiple virtual networks to a single DNS zone." "Autoregistration works only for virtual machines." "DNS records are created automatically only for the primary virtual machine NIC." Source: <https://learn.microsoft.com/azure/dns/private-dns-autoregistration>.

Azure-provided DNS for VMs uses a fixed address: "The Azure DNS IP address is 168.63.129.16. This address is a static IP address and doesn't change." Source: <https://learn.microsoft.com/azure/virtual-network/virtual-networks-name-resolution-for-vms-and-role-instances>. Private zones and links are cheap relative to compute; still tear lab RGs down the same day.

### Standard Load Balancer

**Basic Load Balancer was retired on September 30, 2025.** Overview banner: "On September 30, 2025, Basic Load Balancer was retired." Source: <https://learn.microsoft.com/azure/load-balancer/load-balancer-overview>. New work uses **Standard** only.

Components: frontend IP, backend pool, health probe, load-balancing rule, optional inbound NAT rules, optional outbound rules. "A private IP address creates an internal load balancer. A public IP address creates a public load balancer." Source: <https://learn.microsoft.com/azure/load-balancer/components>. Probes use TCP, HTTP, or HTTPS on Standard. Probe traffic comes from `168.63.129.16`; "The AzureLoadBalancer service tag identifies this source IP address in your network security groups and permits health probe traffic by default." Source: <https://learn.microsoft.com/azure/load-balancer/load-balancer-custom-probe-overview>. Default NSG inbound already allows the `AzureLoadBalancer` tag (A10); a custom Deny that blocks it marks backends down.

Default distribution is five-tuple hash (`loadDistribution: Default`). Session persistence can pin by client IP (two-tuple) or client IP and protocol (three-tuple). Source: <https://learn.microsoft.com/azure/load-balancer/distribution-mode-concepts>. **Inbound NAT** forwards a frontend port to one specific backend instance. **Outbound rules** on a public Standard LB define SNAT: "Outbound rules allow you to explicitly define SNAT(source network address translation) for a public standard load balancer." Source: <https://learn.microsoft.com/azure/load-balancer/outbound-rules>.

```bicep
param location string = resourceGroup().location

resource pip 'Microsoft.Network/publicIPAddresses@2024-05-01' = {
  name: 'lagb-pip-lb-demo'
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
}

resource lb 'Microsoft.Network/loadBalancers@2024-05-01' = {
  name: 'lagb-lb-demo'
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    frontendIPConfigurations: [
      {
        name: 'fe-public'
        properties: {
          publicIPAddress: {
            id: pip.id
          }
        }
      }
    ]
    backendAddressPools: [
      {
        name: 'be-web'
      }
    ]
    probes: [
      {
        name: 'probe-https'
        properties: {
          protocol: 'Tcp'
          port: 9443
          intervalInSeconds: 15
          numberOfProbes: 2
        }
      }
    ]
    loadBalancingRules: [
      {
        name: 'rule-https'
        properties: {
          frontendIPConfiguration: {
            id: resourceId('Microsoft.Network/loadBalancers/frontendIPConfigurations', 'lagb-lb-demo', 'fe-public')
          }
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lagb-lb-demo', 'be-web')
          }
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', 'lagb-lb-demo', 'probe-https')
          }
          protocol: 'Tcp'
          frontendPort: 9443
          backendPort: 9443
          idleTimeoutInMinutes: 4
          loadDistribution: 'Default'
          enableFloatingIP: false
        }
      }
    ]
  }
}
```

**Cost (SPEC 10.7 East US / global LB meter):** Standard LB rules $0.025/hour for the first five rules (**bills even when the LB is internal**); extra rules $0.01/rule/hour; data $0.005/GB; Standard PIP $0.005/hour. Partial hours bill as a full hour. No hourly rule charge if no rules are configured. A two-hour public LB lab with one rule set plus a PIP is about **~$0.06**. Tear down the same day.

### Troubleshooting probes and traffic (tools, not invented output)

When backends look down or clients get no answer, use Azure Monitor metrics on the Standard LB—not guessed CLI dumps. **Health Probe Status** "provides an aggregate or per-endpoint filtered view of each instance endpoint in the load balancer pool." **Data Path Availability** checks the platform path to the frontend independently of your app probe. Source: <https://learn.microsoft.com/azure/load-balancer/load-balancer-standard-diagnostics>. Portal blades and `az network` / Network Watcher helpers exist for live labs; this lesson does not invent probe percentages, nslookup answers, or effective-route tables. Capture those from your own deployment when a `[LAB]` requires them.

## Worked example: Public DNS TTL and caching

You host `ops.grinding.lab` in Azure DNS (no registrar delegation required for this thought experiment). Record set `api` is an A record to `203.0.113.10` with **TTL 900**. You change the A address in the portal to `203.0.113.20`. A laptop that resolved `api` two minutes earlier still uses `203.0.113.10` until its cache expires.

That matches Learn. The Azure DNS FAQ: "New or updated DNS zones and DNS records appear in the Azure DNS name servers within 60 seconds." And: "For changes to existing records, DNS caching by DNS clients and DNS recursive resolvers outside of Azure DNS can affect timing." Source: <https://learn.microsoft.com/azure/dns/dns-faq>. So Azure's name servers pick up the edit within a minute; clients and recursive resolvers can keep serving the old answer for the record set's TTL after that.

**The plausible wrong reading.** You might expect every client to see the new IP the moment the portal save succeeds. They do not. Propagation to Azure DNS name servers is within 60 seconds, and TTL 900 can leave up to fifteen minutes of stale answers at resolvers that honored the previous TTL. Because TTL is how long clients cache the record, lower it before a cutover if you need a shorter cache window; raising it after the change does not flush already-cached answers.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| Zone create vs delegation | Creating a public zone stores records in Azure. Delegation at the registrar makes the internet use those name servers. |
| Public vs private zone | Public answers on the internet (when delegated). Private answers only from linked VNets. |
| Registration vs resolution link | Autoregistration writes VM A records and caps a VNet at one such zone. Resolution-only links can be many per VNet. |
| Probe port vs app port | Probes hit the configured probe port/protocol; traffic uses the rule's backend port. Align them unless you intentionally health-check a different listener. |
| LB rule vs inbound NAT | A rule spreads to a pool. NAT forwards one frontend port to one instance. |
| Hash vs session persistence | Default five-tuple can move a client across backends on a new source port. Client IP affinity pins by two- or three-tuple. |
| Basic vs Standard LB | Basic retired 2025-09-30. Standard is closed by default, supports HTTPS probes and outbound rules, and bills for configured rules. |

## Official docs

These are reference, not the reading. The lesson is the reading; the links are where you go to confirm or go deeper.

- [Azure DNS overview](https://learn.microsoft.com/azure/dns/dns-overview)
- [DNS zones and records](https://learn.microsoft.com/azure/dns/dns-zones-records)
- [Delegate a domain to Azure DNS](https://learn.microsoft.com/azure/dns/dns-delegate-domain-azure-dns)
- [Azure DNS FAQ](https://learn.microsoft.com/azure/dns/dns-faq)
- [Private DNS overview](https://learn.microsoft.com/azure/dns/private-dns-overview)
- [Virtual network links](https://learn.microsoft.com/azure/dns/private-dns-virtual-network-links)
- [Autoregistration](https://learn.microsoft.com/azure/dns/private-dns-autoregistration)
- [Name resolution for VMs](https://learn.microsoft.com/azure/virtual-network/virtual-networks-name-resolution-for-vms-and-role-instances)
- [Load Balancer overview](https://learn.microsoft.com/azure/load-balancer/load-balancer-overview)
- [Load Balancer components](https://learn.microsoft.com/azure/load-balancer/components)
- [Health probes](https://learn.microsoft.com/azure/load-balancer/load-balancer-custom-probe-overview)
- [Distribution modes](https://learn.microsoft.com/azure/load-balancer/distribution-mode-concepts)
- [Outbound rules](https://learn.microsoft.com/azure/load-balancer/outbound-rules)
- [Standard Load Balancer diagnostics](https://learn.microsoft.com/azure/load-balancer/load-balancer-standard-diagnostics)
- [Bastion SKU comparison](https://learn.microsoft.com/azure/bastion/bastion-sku-comparison)

## Check yourself

1. **You create a public zone for a name you do not own. Does Azure refuse the create?**
2. **A VNet already autoregisters into zone A. Can you enable autoregistration into zone B on the same VNet?**
3. **What source address must an NSG allow for Standard LB health probes, and which service tag covers it?**
4. **Does a Standard internal load balancer with a load-balancing rule bill the hourly rule meter while it sits unused?**
5. **What retirement date does Learn state for Basic Load Balancer?**

<details>
<summary>Answers</summary>

1. No. Learn: you do not have to own the domain to create the zone; ownership is required to delegate NS at the registrar.
2. No. A VNet can link to only one private zone with autoregistration enabled.
3. `168.63.129.16`, identified by the `AzureLoadBalancer` service tag (allowed by default inbound NSG rules).
4. Yes. SPEC 10.7: Standard LB rules are $0.025/hour for the first five; that meter applies with rules configured, including internal LBs. Partial hours bill as a full hour.
5. September 30, 2025. Quote: "On September 30, 2025, Basic Load Balancer was retired."

</details>

## Takeaways

- Public zones can exist without delegation; delegation is what makes the internet use Azure's name servers.
- TTL is on the record set; clients cache until it expires, so a portal edit is not globally instant.
- Private resolution needs a VNet link; autoregistration is one zone per VNet and only primary-NIC VM A records.
- Azure-provided DNS and LB probes share `168.63.129.16`; keep `AzureLoadBalancer` allowed.
- Standard LB is the only current SKU; Basic retired 2025-09-30. Rules bill hourly even on internal LBs.
- Diagnose with Health Probe Status and Data Path Availability from your live resource—never invent output.

## Exercises

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-private-dns-zone | WRITE | S | Private zone and VNet link |
| 2 | e02-public-dns-zone-records | WRITE, LAB | S | Public zone records (optional live; no registrar needed; ~$0.02/day zone fee while up) |
| 3 | e03-internal-load-balancer | WRITE | S | Internal Standard LB in Bicep (offline; no live deploy) |
| 4 | e04-broken-health-probe | BUG | S | Why is the backend never healthy? |
| 5 | e05-predict-private-dns-resolution | PREDICT | S | Predict private DNS outcomes from the shipped fixtures |
| 6 | e06-troubleshoot-public-load-balancer | CLI, PORTAL, LAB | M | Public Standard LB probe/rule troubleshooting (~$0.06 for ~2h with one rule + PIP; bills while up) |

## Drills

| # | Folder | Skill |
|---|--------|-------|
| 1 | r01-add-dns-record | Add a DNS record to an existing zone |
| 2 | r02-lb-rule-and-probe | Attach a load-balancing rule and health probe |
