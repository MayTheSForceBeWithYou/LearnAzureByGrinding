# a13-e01-container-registry `[WRITE]` `[LAB]` (S)

## Goal

Write a Basic Azure Container Registry whose name starts with `lagbacra13e01`, with the admin user off and public network access Enabled.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.ContainerRegistry/registries` whose name starts with `lagbacra13e01` (5–50 alphanumeric characters, no hyphen; `uniqueString` is allowed).
- `sku.name` is **Basic**.
- `adminUserEnabled` is **false**. The admin account is disabled by default; leave it off. Source: <https://learn.microsoft.com/azure/container-registry/container-registry-authentication> (Admin account).
- `publicNetworkAccess` is **Enabled**. Private Link and IP network rules are Premium-only; Basic has no private-endpoint path. Sources: <https://learn.microsoft.com/azure/container-registry/container-registry-skus> (SKU features and limits) and <https://learn.microsoft.com/azure/templates/microsoft.containerregistry/registries>.
- Location comes from `location`. Apply `tags: tags` (course set: `course`, `unit`, `exercise`, `expires`, `owner`).
- Do not add a PSRule suppression.

Registry names are globally unique and become the login server (`<name>.azurecr.io`). Source: <https://learn.microsoft.com/azure/container-registry/container-registry-get-started-portal> (Create a container registry).

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

## Lab

Optional. **Cost class:** Azure Container Registry Basic. The Basic registry unit is a **daily** meter: create-and-delete on the same calendar day is still about one day. Tear the registry down the same day.

`up.bicep` deploys one Basic registry named `lagbacra13e01*` with `adminUserEnabled: false` and `publicNetworkAccess: Enabled`. There is no location override in `up.bicep`; lab-up overlays `.lab-env.json` location.

**Cost class (East US, USD, Retail Prices API, queried 2026-12-01 03:38 UTC).** Official page: [Container Registry](https://azure.microsoft.com/pricing/details/container-registry/). SPEC 10.7 lists the same Basic daily meter.

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| Basic registry unit | `serviceName eq 'Container Registry' and armRegionName eq 'eastus'` | Basic Registry Unit | **$0.1666 / day** (~$5 / 30 days) |
| Extra storage | same query, meter Data Stored, sku Basic | Data Stored | **$0.10 / GB-month** (Basic includes 10 GB) |

| Combination | Est. |
|---|---|
| One Basic registry, same calendar day, then deleted | **~$0.17** |
| Left a month | **~$5** plus extra storage above 10 GB |

Tear down the same day: `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`.

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected. A02's budget must already be in place for `lab-up`.

Live deploy is `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .` after `.lab-env.json` exists and the A02 budget is in place. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure.

<details>
<summary>Hint</summary>

`Microsoft.ContainerRegistry/registries@2023-07-01`, name `lagbacra13e01${uniqueString(resourceGroup().id)}`, `sku.name: 'Basic'`, `properties.adminUserEnabled: false`, `properties.publicNetworkAccess: 'Enabled'`, `tags: tags`.

</details>
