# a11-e02-public-dns-zone-records `[WRITE]` `[LAB]` (S)

## Goal

Write a public DNS zone `lagb-a11.net` with no registrar delegation: `www` A, `mail` MX at preference 10, and a TXT verification record, all TTL 3600.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.Network/dnsZones` named `lagb-a11.net` with `location: 'global'`.
- Child `Microsoft.Network/dnsZones/A` named `www`, TTL 3600.
- Child `Microsoft.Network/dnsZones/MX` named `mail`, MX preference **10**, TTL 3600.
- Child `Microsoft.Network/dnsZones/TXT` (apex `@` or any name), TTL 3600, with a verification string.
- There is **no registrar delegation**. You can create the zone and records without owning `lagb-a11.net` at a registrar. Name servers in the zone will not be used on the public internet until you delegate.
- Location comes from `location` except the zone (`global`). Apply `tags: tags` (course set: `course`, `unit`, `exercise`, `expires`, `owner`).
- Do not add a PSRule suppression.

Public zones are a billed Azure resource even when nobody queries them. Source: <https://learn.microsoft.com/azure/dns/dns-zones-records>. Creating a zone without delegation: <https://learn.microsoft.com/azure/dns/dns-delegate-domain-azure-dns>.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

## Lab

Optional. **Cost class:** Azure DNS public zone. The zone **bills monthly even with zero queries**. There is **no registrar delegation** in this lab.

`up.bicep` deploys `lagb-a11.net` plus `www` A, `mail` MX preference 10, and an apex TXT, all TTL 3600. Tear down the same day: the zone charge continues until the zone resource is deleted.

**Cost class (USD, Retail Prices API, queried 2026-11-29 23:42 UTC).** Public DNS is a global meter (`armRegionName` is `Zone 1` / empty, not `eastus`). Official page: [Azure DNS](https://azure.microsoft.com/pricing/details/dns/).

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| Public zone | `serviceName eq 'Azure DNS' and meterName eq 'Public Zone'` | Public Zone, sku Public, **$0.50** per zone per month (first 25); additional zones **$0.10** | as listed |
| Public queries | `serviceName eq 'Azure DNS' and meterName eq 'Public Queries'` | Public Queries **$0.40 / million** then **$0.20 / million** | as listed |

| Combination | Est. |
|---|---|
| One public zone, zero queries, left a calendar month | **$0.50** |
| Same zone, torn down the same day (daily proration of the monthly zone fee) | **~$0.02** |
| Lab queries | typically **$0** |

The **$0.50 / zone / month** meter runs whether or not you delegate the domain and whether or not anyone queries it. Tear down the same day: `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`.

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected. A02's budget must already be in place for `lab-up`.

Live deploy is `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .` after `.lab-env.json` exists and the A02 budget is in place. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure.

<details>
<summary>Hint</summary>

Zone `Microsoft.Network/dnsZones@2018-05-01` named `lagb-a11.net`, `location: 'global'`, `tags: tags`. Child A `www` with `TTL: 3600`. Child MX `mail` with `preference: 10` and `TTL: 3600`. Child TXT with `TTL: 3600`. No NS delegation resource.

</details>
