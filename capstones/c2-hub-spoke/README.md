# C2: Hub-spoke — Network topology

## Overview

You have learned virtual networks, peering, routing, NSGs, Bastion, private access, Azure DNS, and load balancing through units A09–A11. This capstone integrates those skills into a testable hub-and-spoke network: one shared hub, two spokes, bidirectional peering, spoke NSGs, and a private DNS zone linked so name resolution works across the topology.

Attempt this capstone after completing **A11**. You will write a Bicep deployment that builds the hub-and-spoke fabric offline-testable by the harness. Bastion is optional and **off by default**. Azure Firewall and VPN Gateway stay out of scope.

After this capstone you can:
- Compose a hub-and-spoke address plan with non-overlapping spaces and Connected peering both ways
- Attach NSGs that protect spoke subnets without blocking required platform traffic
- Link one private DNS zone to hub and spokes so private names resolve across the topology
- Choose the cheaper path (skip Bastion) or a same-day optional Bastion Basic lab when you need portal RDP/SSH

## What you will build

A resource-group-scoped Bicep deployment that declares:

1. **One hub virtual network** and **two spoke virtual networks** with non-overlapping address spaces and at least one subnet each.
2. **Bidirectional VNet peering** so each hub–spoke pair reaches Connected on both sides. Peering is not transitive; spoke-to-spoke is not required unless the exercise constraints say otherwise.
3. **NSGs** that exist and are associated with the spoke subnets. The exercise checks association only; rule design is left to the student.
4. **A private DNS zone** with virtual network links to the hub and both spokes so linked networks can resolve zone records. Autoregistration choices must respect the one-registration-zone-per-VNet limit from A11.
5. **Optional Bastion** (parameter default **off**). If enabled, use **Basic** in East US: Bastion Developer is free but Learn's Developer region list includes **East US 2** and does not list **East US**. Source: <https://learn.microsoft.com/azure/bastion/bastion-sku-comparison>. Tear Bastion down the same day.

No Azure Firewall, no VPN Gateway, no ExpressRoute. Those remain out of scope per SPEC.

## Cost (SPEC 10.7 East US)

| Resource | Rate / note | Lab guidance |
|----------|-------------|--------------|
| Hub + spoke VNets, peering, NSGs, private DNS links | No direct VNet/peering/NSG hourly charge. A private DNS zone is about **$0.50/zone/month** (pro-rated daily), the same rate SPEC 10.7 lists for Azure DNS zones ([Azure DNS pricing](https://azure.microsoft.com/en-us/pricing/details/dns/)) | Prefer this path; delete the RG when done |
| Azure Bastion Basic (optional) | ~$0.19/hour + Standard static PIP $0.005/hour | **~$0.39–$0.40 for 2 hours.** Left 730 hours: **~$142**. Bills while deployed |
| Bastion Developer | Free where offered | **Not offered in East US** (East US 2 is listed). Course labs use East US |
| Standard public IP (Bastion or other) | $0.005/hour | Bills until the IP resource is deleted |

**Cheaper path:** leave Bastion disabled (the default). You still practice hub, spokes, peering, NSGs, and private DNS offline and can deploy that fabric without the Bastion hourly meter. If you enable Bastion Basic for jump-box access, run it only long enough to finish the check, then tear down the same day.

## Constraints

- **Offline-testable:** the template must compile, lint clean, pass PSRule, and satisfy structural tests without deploying to Azure unless you opt into a live lab path the exercise documents.
- **No Firewall / VPN:** do not add Azure Firewall, VPN Gateway, or ExpressRoute.
- **Bastion optional:** default off. When on, Basic SKU plus AzureBastionSubnet `/26+` and a Standard static public IP; same-day teardown.
- **A02 budget gate:** any live deploy assumes the course budget and tagging rules from A02 are already in place.
- **Teardown:** delete the lab resource group the same day (`lab-down` when the exercise ships it). Leftover Bastion Basic or a Standard public IP is how a short lab becomes a monthly bill.

## Verify

From the capstone exercise folder (`capstones/c2-hub-spoke/e01-hub-spoke-network/`), run:

```powershell
pwsh -File ../../../scripts/check.ps1
```

The harness compiles the template, checks that it is lint- and PSRule-clean, and verifies the required resources and properties are present. It does not deploy to Azure unless you run a documented `lab-up` path separately.

## Acceptance checks

- Hub and two spokes exist with non-overlapping address spaces and Connected peering on both sides of each hub–spoke pair.
- Spoke NSGs exist and are associated with the spoke subnets; rule design is left to the student.
- A private DNS zone is linked to hub and both spokes.
- Bastion is absent unless explicitly enabled; when enabled, it is Basic, tagged, and torn down the same day.
- Offline `check.ps1` / verify-all structural checks pass on the completed template.

## Hints

There is one hint: compose this from patterns you already wrote in A09 (VNets, peering), A10 (NSGs, optional Bastion), and A11 (private DNS links). Integration is the work, not inventing each resource type from scratch.

## Related units

- **A09: Virtual networks, peering, addresses, and routing** — VNets, both-direction peering, non-transitive paths.
- **A10: Network security groups, Bastion, and private access** — NSG rules, Bastion SKUs and East US availability.
- **A11: Azure DNS and load balancing** — private DNS zones, virtual network links, autoregistration limits.

## Exercise

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-hub-spoke-network | WRITE | L | Hub, two spokes, peering, NSGs, private DNS linked to all three; Bastion Basic optional and off by default |
