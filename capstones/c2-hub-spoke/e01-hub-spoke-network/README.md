# c2-e01-hub-spoke-network `[WRITE]` `[LAB]` (L)

## Goal

Write a hub-and-spoke network: hub `10.100.0.0/16`, spokes `10.101.0.0/16` and `10.102.0.0/16`, all names prefixed `lagb-c2`, peering hub↔each spoke both ways, NSGs `nsg-spoke1` and `nsg-spoke2` on the spoke subnets, and private DNS zone `hub.lagb.internal` linked to all three VNets.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

Attempt after A11. Modules inside this exercise folder are allowed. No Azure Firewall. No VPN gateway.

## Constraints

- `targetScope` is `resourceGroup`.
- Three `Microsoft.Network/virtualNetworks` whose names start with `lagb-c2`. Address spaces **exactly** `10.100.0.0/16` (hub), `10.101.0.0/16` (spoke 1), `10.102.0.0/16` (spoke 2).
- Four `Microsoft.Network/virtualNetworks/virtualNetworkPeerings`: hub→spoke1, spoke1→hub, hub→spoke2, spoke2→hub. `allowVirtualNetworkAccess: true`. `allowGatewayTransit` and `useRemoteGateways` false. No VPN gateway, no Azure Firewall.
- NSGs named `nsg-spoke1` and `nsg-spoke2` associated with the spoke subnets.
- One `Microsoft.Network/privateDnsZones` named `hub.lagb.internal` (`location: 'global'`) with a virtual network link to **each** of the three VNets.
- Location comes from `location` except the zone (`global`). Apply `tags: tags` (course set: `course`, `unit`, `exercise`, `expires`, `owner`).
- Do not add a PSRule suppression.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

## Lab

Optional. **Cost class:** the hub-spoke itself (VNets, NSGs, private DNS, peering) is effectively **$0**. Optional Bastion **Basic** plus a Standard static public IP is off by default. Developer is not offered here: Learn's Developer region list does not include East US (checked 2026-11-28; East US 2 is listed), and course labs use East US. Source: <https://learn.microsoft.com/azure/bastion/bastion-sku-comparison> (Regional availability).

`up.bicep` deploys the hub-spoke topology. `deployBastion` default `false`. When true, it adds `AzureBastionSubnet` `/26` in the hub and a Basic Bastion with a Standard static PIP. Pass `-DeployBastion` through lab-up. Example: `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeployBastion`. There is no location override in `up.bicep`; lab-up overlays `.lab-env.json` location. Tear down the same day.

**Cost class (East US, USD, Retail Prices API, queried 2026-11-29 23:42 UTC).** Month = 730 hours. Official pages: [Bastion](https://azure.microsoft.com/pricing/details/azure-bastion/), [IP addresses](https://azure.microsoft.com/pricing/details/ip-addresses/).

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| Bastion Gateway | `serviceName eq 'Azure Bastion' and contains(meterName,'Gateway') and armRegionName eq 'eastus'` | Basic Gateway | **$0.19/hour** |
| Standard static PIP | `serviceName eq 'Virtual Network' and contains(meterName,'Standard IPv4') and armRegionName eq 'eastus'` | Standard IPv4 Static Public IP | **$0.005/hour** |

| Combination | Per hour | Per 730 h month |
|---|---|---|
| Hub-spoke only (`deployBastion=false`) | $0 | **$0** |
| Basic Bastion + Standard static PIP | $0.195 | **~$142.35** |
| One 1-hour test session with Bastion | **$0.195** | — |

Leaving Bastion Basic running costs about **$139/month** (Basic gateway $0.19/hour × 730 = $138.70) plus about **$3.65/month** for the Standard static public IP ($0.005/hour × 730). Tear down the same day: `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`.

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected. A02's budget must already be in place for `lab-up`.

Live deploy is `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .` after `.lab-env.json` exists and the A02 budget is in place. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure.

<details>
<summary>Hint</summary>

Three VNets named `lagb-c2-*` with those `/16` prefixes. Four peering child resources, both directions, no gateway flags. NSGs `nsg-spoke1` and `nsg-spoke2` on the spoke subnets. Zone `hub.lagb.internal` at `location: 'global'` with three `virtualNetworkLinks`. Modules in this folder are allowed. `tags: tags`.

</details>
