# a14-e06-custom-domain-and-managed-cert `[WRITE]` `[LAB]` (M)

## Goal

Declare a **B1 Basic** Linux plan `asp-a14e06-*` and app `app-a14e06-*`, plus a **conditional** `hostNameBinding` and App Service **managed certificate** (SNI) for parameter `customHostName` (default empty = no binding). Live path value: `az104-lab.skopekreep.com`.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.Web/serverfarms` named with prefix `asp-a14e06-`, SKU `B1` (Basic). Linux: `kind: 'linux'`, `properties.reserved: true`.
- One `Microsoft.Web/sites` named with prefix `app-a14e06-*`. `httpsOnly: true`, `minTlsVersion: '1.2'`, `ftpsState: 'FtpsOnly'`. `identity: { type: 'SystemAssigned' }` (`Azure.AppService.ManagedIdentity`).
- Parameter `customHostName` (already declared). When it is not empty, emit `Microsoft.Web/sites/hostNameBindings` and `Microsoft.Web/certificates` for that name, with `sslState: 'SniEnabled'`. When it is empty, those resources may still appear in the compiled template behind a condition.
- **DNS records are manual steps at the student's own DNS host.** Do not put registrar credentials, zone files, or secrets in this repo. Never touch the root of `skopekreep.com`. The live path is the **subdomain** `az104-lab.skopekreep.com` only.
- For a subdomain, create a **CNAME** from `az104-lab` to the app's `*.azurewebsites.net` host, and a **TXT** at `asuid.az104-lab` with the app's domain verification ID. Source: <https://learn.microsoft.com/azure/app-service/app-service-web-tutorial-custom-domain> (Subdomain, CNAME record table).
- Custom domains are **0** on Free; **500** on Basic+. Custom-domain SSL on Basic is **unlimited SNI SSL**. App Service managed certificates are a Basic+ feature. Source: <https://learn.microsoft.com/azure/azure-resource-manager/management/azure-subscription-service-limits> (Azure App Service limits) and <https://learn.microsoft.com/azure/app-service/app-service-web-tutorial-custom-domain> (TLS/SSL certificate: "select App Service Managed Certificate if your app is in the Basic tier or higher").
- Managed-cert preconditions (subdomain): CNAME mapped **directly** to `*.azurewebsites.net` (no intermediate CNAME); plan Basic or higher; custom domain already mapped; not a wildcard; not exportable. Source: <https://learn.microsoft.com/azure/app-service/configure-ssl-certificate> (Create a free managed certificate). SNI vs IP SSL: IP-based SSL is Standard or higher; this exercise uses SNI. Source: <https://learn.microsoft.com/azure/app-service/configure-ssl-bindings>.
- Location from `location`. `tags: tags`. No PSRule suppression. No `skopekreep.com` credentials anywhere.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

## Lab

Optional. **Cost class:** App Service plan B1 Basic. An **empty plan still bills**. Tear down the same day.

`up.bicep` deploys Linux B1 and the app on the default host. Custom-domain TLS is **not** one deployment: App Service will not issue a managed certificate until the hostname is already mapped, and it will not map the hostname until DNS exists.

1. Default (plan + app only; no hostname, no cert): `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .`. Note the `appName`, `defaultHostName`, and `customDomainVerificationId` outputs.
2. **DNS prerequisite (at your own DNS host, not in this repo).** For the subdomain `az104-lab.skopekreep.com` create:
   - **CNAME** `az104-lab` → `<appName>.azurewebsites.net` (the `defaultHostName` output)
   - **TXT** `asuid.az104-lab` → the `customDomainVerificationId` output
   Wait until both records resolve. Do not pass `-DeployCustomDomain` until they do. Subdomain CNAME + `asuid` TXT: <https://learn.microsoft.com/azure/app-service/app-service-web-tutorial-custom-domain> (Subdomain, CNAME record table; Domain validation). Managed-certificate prerequisite: map the domain to the app first — <https://learn.microsoft.com/azure/app-service/configure-ssl-certificate> (Prerequisites, "For free certificates only": "Map the domain where you want the certificate to App Service"). Subdomain CNAME must point **directly** at `*.azurewebsites.net` (same page, Subdomain). After the certificate exists you still add an SNI binding: <https://learn.microsoft.com/azure/app-service/configure-ssl-bindings> (Add the binding).
3. Then: `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeployCustomDomain -CustomHostName az104-lab.skopekreep.com`

   lab-up forwards that switch into `up.ps1`, which runs **two** deployments in order: hostname binding without TLS, then the managed certificate and SNI binding. Putting the cert and the SNI binding in the same first deployment fails until the CNAME and `asuid` TXT exist and the hostname is already on the app.

**Cost class (East US, USD, Retail Prices API, queried 2026-12-01 03:37:43 UTC).** Month = 730 hours. Official pages: [App Service Linux](https://azure.microsoft.com/pricing/details/app-service/linux/), [App Service Windows](https://azure.microsoft.com/pricing/details/app-service/windows/). SNI TLS is free; IP-based TLS is a separate hourly charge (not used here). Source: <https://learn.microsoft.com/azure/app-service/overview-hosting-plans> (Cost of App Service plans).

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| B1 Linux | `contains(productName, 'Azure App Service') and armRegionName eq 'eastus' and contains(skuName, 'B1') and priceType eq 'Consumption'` | Azure App Service Basic Plan - Linux, meter **B1** | **$0.017/hour** |
| B1 Windows | same filter | Azure App Service Basic Plan, meter **B1 App** | **$0.075/hour** |

| Combination | Est. |
|---|---|
| Linux B1, 1–2 hour lab, deleted the same day | **~$0.02–$0.03** |
| Linux B1 left 730 hours (empty plan still bills) | **~$12.41** |

Tear down: `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`.

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected. A02's budget must already be in place for `lab-up`. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure.

<details>
<summary>Hint</summary>

B1 Linux plan `asp-a14e06-…`, app `app-a14e06-…`. `resource hostBind 'Microsoft.Web/sites/hostNameBindings@2024-04-01' = if (!empty(customHostName)) { ... sslState: 'SniEnabled' }`. `resource cert 'Microsoft.Web/certificates@2024-04-01' = if (!empty(customHostName)) { properties: { serverFarmId, canonicalName: customHostName } }`. DNS CNAME + `asuid.az104-lab` TXT stay outside the template.

</details>
