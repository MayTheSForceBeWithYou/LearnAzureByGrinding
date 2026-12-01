# a14-e02-scale-and-network-settings `[MODIFY]` (S)

## Goal

Scale plan `asp-a14e02-*` from **B1 capacity 1** to **S1 capacity 2**, and add an inbound IP allow rule `allow-office` for `203.0.113.0/24` at priority **100**. That rule is the **networking settings** work for this unit.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- Keep the Linux plan `asp-a14e02-web` and the app `app-a14e02-web`. Do not drop HTTPS, TLS 1.2, FtpsOnly, or `identity.type: 'SystemAssigned'`.
- `sku.name` is `S1`. `sku.capacity` is `2`. Scale-out maximum on Standard is 10 dedicated instances. Source: <https://learn.microsoft.com/azure/azure-resource-manager/management/azure-subscription-service-limits> (Azure App Service limits). Free and Shared cannot scale out.
- Add `siteConfig.ipSecurityRestrictions` with one Allow rule named `allow-office`, `ipAddress: '203.0.113.0/24'`, `priority: 100`. Learn: when one or more entries exist, an implicit deny-all is at the end of the list. Source: <https://learn.microsoft.com/azure/app-service/app-service-ip-restrictions>.
- Access restrictions are available on every App Service tier (512 rules per app), including Free. Source: same limits table.
- VNet integration is **not** required here. It is a Basic+ feature and needs a subnet in the template; this exercise grades the IP allow list instead.
- Location from `location`. `tags: tags`. No PSRule suppression.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

Change `sku.name` to `'S1'`, `sku.tier` to `'Standard'`, `sku.capacity` to `2`. On the app, set `siteConfig.ipSecurityRestrictions` to one object: `name: 'allow-office'`, `ipAddress: '203.0.113.0/24'`, `action: 'Allow'`, `priority: 100`.

</details>
