# a14-e03-deployment-slots `[WRITE]` `[LAB]` (M)

## Goal

Declare an **S1 Standard** Linux plan `asp-a14e03-*`, app `app-a14e03-*`, a deployment slot named `staging`, and a sticky (slot) app setting `SLOT_ROLE`.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.Web/serverfarms` named with prefix `asp-a14e03-`, SKU `S1` (Standard). Linux: `kind: 'linux'`, `properties.reserved: true`.
- One `Microsoft.Web/sites` named with prefix `app-a14e03-` on that plan. `httpsOnly: true`, `minTlsVersion: '1.2'`, `ftpsState: 'FtpsOnly'`.
- One `Microsoft.Web/sites/slots` named `staging`.
- Sticky setting `SLOT_ROLE`: list it in `Microsoft.Web/sites/config` named `slotConfigNames` (`appSettingNames` includes `SLOT_ROLE`). Set a value on the production app and on the slot (for example `production` / `staging`).
- Location from `location`. `tags: tags`. `identity: { type: 'SystemAssigned' }` on the app and the slot (`Azure.AppService.ManagedIdentity`). No PSRule suppression.

Deployment slots require **Standard, Premium, or Isolated**. They are not on Free, Shared, or Basic. Staging slots per app: Standard **5**. Source: <https://learn.microsoft.com/azure/app-service/deploy-staging-slots> (Prerequisites / Add a slot) and <https://learn.microsoft.com/azure/azure-resource-manager/management/azure-subscription-service-limits> (Azure App Service limits).

Slot-specific app settings stay with the slot on a swap; non-sticky app settings follow the content. Source: <https://learn.microsoft.com/azure/app-service/deploy-staging-slots> (Which settings are swapped).

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

## Lab

Optional. **Cost class:** App Service plan S1 Standard. An **empty plan still bills**. Tear down the same day.

`up.bicep` deploys Linux S1 `asp-a14e03-${uniqueString(resourceGroup().id)}`, app `app-a14e03-${uniqueString(resourceGroup().id)}`, slot `staging`, and sticky `SLOT_ROLE`. Live deploy: `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .` after `.lab-env.json` exists and the A02 budget is in place.

**Cost class (East US, USD, Retail Prices API, queried 2026-12-01 03:37:50 UTC).** Month = 730 hours. Official pages: [App Service Linux](https://azure.microsoft.com/pricing/details/app-service/linux/), [App Service Windows](https://azure.microsoft.com/pricing/details/app-service/windows/).

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| S1 Linux | `contains(productName, 'Azure App Service') and armRegionName eq 'eastus' and contains(skuName, 'S1') and priceType eq 'Consumption'` | Azure App Service Standard Plan - Linux, meter **S1 App** | **$0.095/hour** |
| S1 Windows | same filter | Azure App Service Standard Plan, meter **S1 App** | **$0.10/hour** |

| Combination | Est. |
|---|---|
| Linux S1, 1–2 hour lab, deleted the same day | **~$0.10–$0.19** |
| Linux S1 left 730 hours (empty plan still bills) | **~$69.35** |

Tear down: `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`.

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected. A02's budget must already be in place for `lab-up`. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure.

<details>
<summary>Hint</summary>

S1 Linux plan, app on that plan, child slot `staging`, and `Microsoft.Web/sites/config` named `slotConfigNames` with `appSettingNames: ['SLOT_ROLE']`. Put `SLOT_ROLE` in `siteConfig.appSettings` on both the app and the slot.

</details>
