# A14: Azure App Service

## Advance organizer

You have run VMs and containers. This unit teaches Azure App Service: plans and plan scaling, web apps, TLS and certificates, custom DNS mapping, backup, networking (access restrictions), and deployment slots. After this unit you can provision a plan and app in Bicep, state which SKUs unlock custom-domain TLS and slots, follow the live skopekreep subdomain path or the no-domain alternative, and tear empty paid plans down because they still bill.

You must already know: **A00**, **A01**, **A02**, and **A11** (public DNS zones, delegation, TTL).

After this unit you can:
- Provision an App Service plan and a Linux or Windows web app
- Scale a plan up (SKU) and out (instance count) and name what empty plans cost
- Configure HTTPS-only and certificates, including App Service managed certificates (SNI)
- Map a custom DNS name (live path: subdomain of `skopekreep.com`) or use the no-domain alternative
- Configure backup and access restrictions
- Explain deployment slots and what a swap moves versus what stays slot-specific

## Foundations

### Plans, apps, and scaling

"An Azure App Service plan defines a set of compute resources for a web app to run." Source: <https://learn.microsoft.com/azure/app-service/overview-hosting-plans>. The plan sets OS, region, instance size, instance count, and pricing tier. Apps in one plan share the VM instances: "All apps in an App Service plan scale together, because they share the same underlying compute resources (VM instances)." Free/Shared cannot scale out. Dedicated tiers bill per VM instance in the plan—even with zero apps.

| SKU | Role in this course | Limits that matter here |
|-----|---------------------|-------------------------|
| F1 Free | Default cheap path | $0; no custom-domain TLS; no deployment slots |
| B1 Basic | Custom domain + managed cert (SNI) | Linux ~$0.017/hour East US (SPEC 10.7); empty plan still bills |
| S1 Standard | Deployment slots | Linux ~$0.095/hour; empty plan still bills |

```bicep
param location string = resourceGroup().location

resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: 'lagb-asp-batch'
  location: location
  sku: {
    name: 'F1'
    capacity: 1
  }
  properties: {
    reserved: true
  }
}

resource site 'Microsoft.Web/sites@2023-12-01' = {
  name: 'lagb-app-batchdemo'
  location: location
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'NODE|20-lts'
      ftpsState: 'Disabled'
    }
  }
}
```

**Cost (SPEC 10.7 East US):** F1 **$0.00**. B1 Linux ~**$0.03–$0.15** for two hours; S1 Linux ~**$0.19–$0.20**. Tear down apps **and** plans; an empty paid plan still bills.

### Certificates, TLS, and custom DNS

Custom domain mapping requires a paid tier: "The web app's App Service plan must be a paid tier, not the Free (F1) tier." Source: <https://learn.microsoft.com/azure/app-service/app-service-web-tutorial-custom-domain>. Managed certificates need Basic or higher: "The app's App Service plan must be in the Basic, Standard, Premium, or Isolated tier." Source: <https://learn.microsoft.com/azure/app-service/configure-ssl-certificate>. SNI TLS connections are free on the hosting-plan cost page. Hosting plans also note: "You aren't charged for using the App Service features that are available to you" including configuring custom domains and TLS, with separate charges for purchased App Service certificates and IP-based TLS.

**Live path (Nathan):** map a **subdomain of `skopekreep.com`**, never the root of that zone, so apex records stay undisturbed. The unit's live exercises use that delegated path; worked examples below use a different example name so exercise literals stay unspoiled.

**No-domain alternative:** keep the built-in `*.azurewebsites.net` HTTPS host; practice records in an Azure DNS public zone **without** registrar delegation (visible in portal, not internet-resolvable until NS delegated); optionally buy a cheap domain at a third-party registrar—Azure DNS does not sell domains. Pricing FAQ: "You do not need to purchase a domain to host a DNS zone in Azure DNS. You can create a DNS zone at any time without owning the domain name." And: "No, Azure DNS does not currently support purchasing of domain names." Source: <https://azure.microsoft.com/pricing/details/dns/>. Zone fee ~$0.50/month daily-prorated (SPEC 10.7 ~$0.02 for a one-day lab).

### Backup and networking settings

"Back up and restore is supported in the Basic, Standard, Premium, and Isolated tiers." Source: <https://learn.microsoft.com/azure/app-service/manage-backup>. Automatic backups need no storage account; custom backups do. Access restrictions are a priority-ordered allow/deny list at the front end: "When there are one or more entries, an implicit deny all exists at the end of the list." Source: <https://learn.microsoft.com/azure/app-service/app-service-ip-restrictions>. A matching deny yields HTTP 403.

### Deployment slots

"This approach is available if you run in the Standard, Premium, or Isolated tier of an App Service plan. Deployment slots are live apps with their own host names." Source: <https://learn.microsoft.com/azure/app-service/deploy-staging-slots>. "There's no extra charge for using deployment slots." Slot-specific settings (for example connection strings marked sticky) stay with the slot across a swap; other settings ride with the content. Swap warms the source slot with target settings before flipping routing so the target stays online.

## Worked example: Slot swap sticky settings

App `lagb-app-batchdemo` runs on S1 with a non-production slot named `preview`. App setting `SITE_ROLE` is sticky (slot-specific) and equals `canary` on `preview` and `live` on production. Setting `TOGGLE_X` is not sticky. You swap `preview` into production.

After the swap, production still shows `SITE_ROLE=live` (sticky stayed with the production slot), while `TOGGLE_X` now has whatever value rode in with the `preview` content. The `preview` slot holds the former production content.

**The plausible wrong reading.** You might expect every app setting to follow the bits you just swapped. Sticky settings do not; they are pinned to the slot name. Mark only environment-specific secrets and URLs sticky; leave versioned feature toggles non-sticky if they should move with the code.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| F1 vs B1 vs S1 | F1: $0, no custom-domain TLS, no slots. B1: custom domain + managed cert. S1+: slots. |
| Scale up vs scale out | Up changes SKU/size. Out changes instance count. Free/Shared cannot scale out. |
| Empty plan vs deleted plan | Empty paid plan still bills compute. Delete the plan to stop the meter. |
| Managed cert vs IP SSL | Managed cert uses SNI (Basic+). IP-based SSL needs Standard+ and a dedicated address. |
| Live DNS vs undelegated zone | Live path resolves on the internet. Undelegated Azure DNS shows records in portal only until NS delegation. |
| Sticky vs swapped settings | Sticky stays with the slot. Non-sticky rides with the swapped content. |

## Official docs

These are reference, not the reading. The lesson is the reading; the links are where you go to confirm or go deeper.

- [App Service plans](https://learn.microsoft.com/azure/app-service/overview-hosting-plans)
- [Custom domain](https://learn.microsoft.com/azure/app-service/app-service-web-tutorial-custom-domain)
- [TLS/SSL certificates](https://learn.microsoft.com/azure/app-service/configure-ssl-certificate)
- [Deployment slots](https://learn.microsoft.com/azure/app-service/deploy-staging-slots)
- [Back up an app](https://learn.microsoft.com/azure/app-service/manage-backup)
- [Access restrictions](https://learn.microsoft.com/azure/app-service/app-service-ip-restrictions)
- [Azure DNS pricing / FAQ](https://azure.microsoft.com/pricing/details/dns/)
- [App Service Linux pricing](https://azure.microsoft.com/pricing/details/app-service/linux/)

## Check yourself

1. **Can an F1 app bind an App Service managed certificate to a custom domain?**
2. **An S1 plan has no apps left in it. Does the plan still bill?**
3. **Do deployment slots require S1 or higher?**
4. **You create an Azure DNS public zone but never change registrar NS records. Will the internet resolve your records?**
5. **After you add one Allow access-restriction rule and leave unmatched as deny, can arbitrary internet clients still reach the app?**

<details>
<summary>Answers</summary>

1. No. Custom domains need a paid tier; managed certificates need Basic or higher. F1 is neither.
2. Yes. Dedicated tiers bill the plan's VM instances; an empty plan still bills until deleted.
3. Yes. Learn: slots require Standard, Premium, or Isolated.
4. No. Without NS delegation, the zone exists in Azure but the public internet does not use it. DNS pricing FAQ: ownership/delegation is required to link into the global hierarchy.
5. No. One or more rules imply deny-all at the end; clients outside the Allow CIDR get 403.

</details>

## Takeaways

- F1 is free and limited; B1 unlocks custom-domain managed certs; S1 unlocks slots—and paid plans bill while they exist.
- Live custom DNS for this course is a subdomain of `skopekreep.com`; the no-domain path uses `*.azurewebsites.net` plus optional undelegated Azure DNS practice.
- Azure DNS does not sell domains; undelegated zones are portal-visible only until NS delegation.
- Access restrictions are priority lists with an implicit deny when any rule exists.
- Slot swaps move content and non-sticky settings; sticky settings stay with the slot.

## Exercises

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-plan-and-web-app | WRITE | S | Plan + web app (F1 default) |
| 2 | e02-scale-and-network-settings | MODIFY | S | Scale plan and access restrictions |
| 3 | e03-deployment-slots | WRITE, LAB | M | Optional S1 slots lab |
| 4 | e04-broken-slot-plan-tier | BUG | S | Slots on a plan that cannot host them |
| 5 | e05-predict-slot-swap | PREDICT | S | What moves on swap? |
| 6 | e06-custom-domain-and-managed-cert | PORTAL, LAB | M | Optional B1 custom domain + managed cert (skopekreep subdomain path) |
| 7 | e07-no-domain-alternative-path | CLI, PORTAL | M | Default host TLS, undelegated Azure DNS, backup via CLI |

## Drills

| # | Folder | Skill |
|---|--------|-------|
| 1 | r01-app-service-https-only | Set HTTPS-only on an App Service |
| 2 | r02-plan-scale-out-capacity | Scale out an App Service plan's capacity |
