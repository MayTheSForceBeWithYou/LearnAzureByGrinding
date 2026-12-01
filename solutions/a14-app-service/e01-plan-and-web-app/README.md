# a14-e01-plan-and-web-app `[WRITE]` (S)

## Goal

Declare a **Free F1 Linux** App Service plan `asp-a14e01-*` and a web app `app-a14e01-*` on the default `*.azurewebsites.net` host, with HTTPS-only, TLS 1.2, and FTPS-only.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.Web/serverfarms` whose name starts with `asp-a14e01-`. SKU `F1` (Free). Linux: `kind: 'linux'` and `properties.reserved: true`.
- One `Microsoft.Web/sites` whose name starts with `app-a14e01-`, on that plan, default host only (no custom domain).
- `httpsOnly: true`. `siteConfig.minTlsVersion: '1.2'`. `siteConfig.ftpsState: 'FtpsOnly'`.
- Set `siteConfig.linuxFxVersion` (use the `linuxFxVersion` parameter). Location from `location`. `tags: tags`. `identity: { type: 'SystemAssigned' }` on the app (`Azure.AppService.ManagedIdentity`). No PSRule suppression.

**F1 Linux is supported.** App Service limits: Free includes **Linux code-only and containers**. Custom domains on Free are **0** (`azurewebsites.net` subdomain only); custom-domain SSL and managed certificates are **not** on Free; staging slots are **not** on Free. Source: <https://learn.microsoft.com/azure/azure-resource-manager/management/azure-subscription-service-limits> (Azure App Service limits).

Learn's Bicep quickstart deploys **F1 Linux** with `sku: 'F1'`, `kind: 'linux'`, `properties.reserved: true`, and `linuxFxVersion` default `node|24-lts`. Source: <https://learn.microsoft.com/azure/app-service/provision-resource-bicep>. Current Linux runtime strings: `az webapp list-runtimes --os linux`. The shipped default is `NODE|24-lts` (same stack as that sample).

Default `*.azurewebsites.net` host is already covered by a platform wildcard certificate. Source: <https://learn.microsoft.com/azure/app-service/overview-tls> (TLS/SSL certificates on App Service).

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

`Microsoft.Web/serverfarms@2023-12-01` named `asp-a14e01-…`, `sku.name: 'F1'`, `kind: 'linux'`, `properties.reserved: true`, `tags: tags`. Then `Microsoft.Web/sites@2024-04-01` named `app-a14e01-…`, `identity: { type: 'SystemAssigned' }`, `serverFarmId: plan.id`, `httpsOnly: true`, `siteConfig: { linuxFxVersion, minTlsVersion: '1.2', ftpsState: 'FtpsOnly' }`.

</details>
