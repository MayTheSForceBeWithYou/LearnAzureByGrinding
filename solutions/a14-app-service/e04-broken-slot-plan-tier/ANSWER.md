# a14-e04-broken-slot-plan-tier

## What was wrong
App `app-a14e04-web` declared slot `staging` on Linux plan `asp-a14e04-web` whose SKU was **F1 Free**. Deployment slots are not available on Free or Basic.

## Mechanism
Slots require the **Standard, Premium, or Isolated** tier of an App Service plan. The compiled Bicep is valid; Azure rejects the slot at deploy time on F1/B1. Staging slots per app: empty on Free / Shared / Basic; **5** on Standard. Source: <https://learn.microsoft.com/azure/app-service/deploy-staging-slots> ("This approach is available if you run in the Standard, Premium, or Isolated tier of an App Service plan") and <https://learn.microsoft.com/azure/azure-resource-manager/management/azure-subscription-service-limits> (Azure App Service limits). The fix is `sku.name: 'S1'`, `sku.tier: 'Standard'`. The app and the slot stay.

## Which tool showed it
Pester `puts the staging slot on a plan SKU that supports slots (Standard or higher)`. No `Azure.Pillar.Security.L1` rule fires on a slot declared against F1 (report: none this run unless PSRule later lists one).
