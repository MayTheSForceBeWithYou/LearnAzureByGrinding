# a10-r02-bastion-developer `[DRILL]` (S)

## Skill

Attach a **Basic** SKU Bastion to a VNet: add `AzureBastionSubnet` (`/26` or larger) and a `bastionHosts` resource whose `ipConfigurations` use that subnet and the given Standard public IP.

This drill is **Basic**, not Developer. Bicep/ARM can deploy Developer (`sku.name: 'Developer'` plus `properties.virtualNetwork.id`, no AzureBastionSubnet, no public IP). Source: <https://learn.microsoft.com/azure/templates/microsoft.network/bastionhosts> (`sku` allows `Developer`; `virtualNetwork` is "required for Developer Bastion Host only"). Developer is **not** in East US. Learn's SKU comparison lists Developer in East US **2**, Central US, West US, and others — East US is absent. Course labs use East US. Sources: <https://learn.microsoft.com/azure/bastion/bastion-sku-comparison> (Regional availability) and <https://learn.microsoft.com/azure/bastion/configuration-settings> (AzureBastionSubnet `/26` or larger; public IP Standard + static, except Developer).

## Rules

Fresh copy via `scripts/rep.ps1`. You may consult `az --help` and Microsoft Learn. No live Azure. No hints. Do not declare a `publicIPAddresses` resource; use `publicIpId`.

## Target

About 10 minutes per rep. Three reps on different days.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Optional costly lab files in this folder

`up.bicep`, `up.bicepparam`, `up.ps1`, and `down.ps1` follow the C1 lab contract (LabGuard, no login, honour `-WhatIf`). They are **not** the graded drill. SPEC 4.2: a drill's tags are `@('DRILL')` only, so `scripts/lab/lab-up.ps1` will refuse this folder until the harness allows a lab beside a drill. Compile `up.bicep` locally if you want to read it. Live deploy is student-run, never CI.

**Cost class (East US, USD, Retail Prices API, queried 2026-11-28T21:04:29Z).** Month = 730 hours. Official pages: [Bastion](https://azure.microsoft.com/pricing/details/azure-bastion/), [IP addresses](https://azure.microsoft.com/pricing/details/ip-addresses/), [Linux VMs](https://azure.microsoft.com/pricing/details/virtual-machines/linux/), [Managed Disks](https://azure.microsoft.com/pricing/details/managed-disks/), [Private Link](https://azure.microsoft.com/pricing/details/private-link/).

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| Bastion Developer | `serviceName eq 'Azure Bastion' and contains(meterName,'Developer')` | **no meter** (0 items; matches SPEC 10.7) | $0/hour |
| Bastion Gateway | `serviceName eq 'Azure Bastion' and contains(meterName,'Gateway') and armRegionName eq 'eastus'` | Basic Gateway $0.19/hour; Standard Gateway $0.29/hour; Standard Additional Gateway $0.14/hour | as listed |
| Standard static PIP | `serviceName eq 'Virtual Network' and contains(meterName,'Standard IPv4') and armRegionName eq 'eastus'` | Standard IPv4 Static Public IP | $0.005/hour |
| Linux B1s | `armSkuName eq 'Standard_B1s' and armRegionName eq 'eastus' and priceType eq 'Consumption'` | Virtual Machines BS Series | $0.0104/hour |
| OS disk | `productName eq 'Standard HDD Managed Disks' and meterName eq 'S4 LRS Disk' and armRegionName eq 'eastus'` | S4 LRS Disk | $1.536/month (~$0.0021/hour) |
| Private endpoint (context) | `contains(productName,'Private Link') and (armRegionName eq 'eastus' or armRegionName eq 'Global')` | Standard Private Endpoint (Global) | $0.01/hour |

| Combination | Per hour | Per 730 h month |
|---|---|---|
| Developer (no PIP, no dedicated host) | $0 | $0 |
| Basic + Standard static PIP | $0.195 | **~$142.35** |
| Standard + Standard static PIP (base includes two instances) | $0.295 | **~$215.35** |
| B1s Linux + S4 disk (add when `deployTestVm=true`) | ~$0.0125 | ~$9.13 |

Leaving Basic or Standard running costs about **$140–$220 a month plus the IP**. A connection test needs the VM (`deployTestVm=true`); that VM has no public IP, SSH-key auth only, password auth off, empty NSGs on NIC and subnet, and auto-shutdown. You supply `sshPublicKey` at deploy time. Never commit a real key. Tear down the same day: after the harness accepts this lab, `pwsh -File ../../../../scripts/lab/lab-down.ps1 -Path .`.

Params on `up.bicep`: `bastionSku` allowed `Developer` / `Basic` / `Standard` (default **Basic**, because Developer is missing from East US); `deployTestVm` default `false`. Basic/Standard add `AzureBastionSubnet` `/26` and a Standard static PIP. Developer uses `virtualNetwork.id` only.

**Nothing in this lab is assigned at subscription scope.** A02's budget must already be in place for `lab-up`.

## Verify

From this folder: `pwsh -File ../../../../scripts/check.ps1`. Copy a fresh rep with `pwsh -File ../../../../scripts/rep.ps1 .` (trailing dot required), then from the repo root `pwsh -File scripts/check.ps1 -Path reps/<id>/<stamp>`.
