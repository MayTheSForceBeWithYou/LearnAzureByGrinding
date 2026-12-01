# A14: Azure App Service

## Advance organizer

You have run VMs and containers. This unit teaches Azure App Service: plans and plan scaling, web apps, TLS and certificates, custom DNS mapping, backup, networking (access restrictions), and deployment slots. After this unit you can provision a plan and app in Bicep, state which SKUs unlock custom domains (and managed certs) and slots, follow the live skopekreep subdomain path or the no-domain alternative, and tear empty paid plans down because they still bill.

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
| F1 Free | Default cheap path | $0; no custom domains; no deployment slots |
| B1 Basic | Custom domain + managed cert (SNI) | Linux ~$0.017/hour East US (SPEC 10.7); empty plan still bills |
| S1 Standard | Deployment slots | Linux ~$0.095/hour; empty plan still bills |

```bicep
param location string = resourceGroup().location

resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: 'lagb-asp-batch'
  location: location
  kind: 'linux'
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
      ftpsState: 'Disabled'
    }
  }
}
```

Set the Linux runtime stack with `siteConfig.linuxFxVersion` on the web app (value chosen in the exercises, not shown here). Learn's App Service Bicep quickstart shows the same property: <https://learn.microsoft.com/azure/app-service/provision-resource-bicep>.

**Cost (SPEC 10.7 East US):** F1 **$0.00**. B1 Linux $0.017/h (~$0.03 for 2h), Windows $0.075/h (~$0.15); S1 Linux $0.095/h (~$0.19), Windows $0.10/h (~$0.20). Tear down apps **and** plans; an empty paid plan still bills. Cite also [App Service Linux pricing](https://azure.microsoft.com/pricing/details/app-service/linux/) and [Windows](https://azure.microsoft.com/pricing/details/app-service/windows/).

### Certificates, TLS, and custom DNS

Custom domain mapping requires a paid tier: "The web app's App Service plan must be a paid tier, not the Free (F1) tier." Source: <https://learn.microsoft.com/azure/app-service/app-service-web-tutorial-custom-domain>. F1 therefore cannot host a custom domain at all—not only custom-domain TLS. Managed certificates need Basic or higher: "The app's App Service plan must be in the Basic, Standard, Premium, or Isolated tier." Source: <https://learn.microsoft.com/azure/app-service/configure-ssl-certificate>. Hosting plans: "Server Name Indication (SNI) TLS connections are free." And: "You aren't charged for using the App Service features that are available to you." Exceptions listed there include purchased App Service certificates and IP-based TLS connections. Source: <https://learn.microsoft.com/azure/app-service/overview-hosting-plans>.

For a subdomain such as `shop.example-lab.net`, Learn recommends a CNAME to the app's default hostname: "The CNAME maps to the app's default hostname instead, which is less susceptible to change." And: "For each custom domain in App Service, you need two DNS records with your domain provider." With a CNAME mapping, the verification TXT uses host `asuid.<subdomain>` (Learn's example for `www` is `asuid.www`): "App Service accesses the asuid.<subdomain> TXT record to verify your ownership of the custom domain." Source: <https://learn.microsoft.com/azure/app-service/app-service-web-tutorial-custom-domain>. Point the CNAME at the app's `*.azurewebsites.net` hostname from the portal Overview blade, and create the matching `asuid.shop` TXT with the domain verification ID App Service shows.

**Live path (Nathan):** map a **subdomain of `skopekreep.com`**, never the root of that zone, so apex records stay undisturbed. The unit's live exercises use that delegated path; the generic `shop.example-lab.net` records above are only a teaching shape.

**No-domain alternative:** keep the built-in `*.azurewebsites.net` HTTPS host; practice records in an Azure DNS public zone **without** registrar delegation (visible in portal, not internet-resolvable until NS delegated); optionally buy a cheap domain at a third-party registrar—Azure DNS does not sell domains. Pricing FAQ: "You do not need to purchase a domain to host a DNS zone in Azure DNS. You can create a DNS zone at any time without owning the domain name." And: "No, Azure DNS does not currently support purchasing of domain names." Source: <https://azure.microsoft.com/pricing/details/dns/>. Zone fee ~$0.50/month daily-prorated (SPEC 10.7 ~$0.02 for a one-day lab).

### Backup and networking settings

"Back up and restore is supported in the Basic, Standard, Premium, and Isolated tiers." Source: <https://learn.microsoft.com/azure/app-service/manage-backup>. Automatic backups need no storage account; custom backups do. Access restrictions are a priority-ordered allow/deny list at the front end: "When there are one or more entries, an implicit deny all exists at the end of the list." Source: <https://learn.microsoft.com/azure/app-service/app-service-ip-restrictions>. A matching deny yields HTTP 403.

### Deployment slots

"This approach is available if you run in the Standard, Premium, or Isolated tier of an App Service plan. Deployment slots are live apps with their own host names." Source: <https://learn.microsoft.com/azure/app-service/deploy-staging-slots>. "There's no extra charge for using deployment slots." Slot create, swap behavior, and which settings are slot-specific are exercise work; read that Learn page when you reach the slots labs.

## Worked example: Empty paid plan still bills

You finish an optional B1 lab on `lagb-app-batchdemo`, delete the web app in the portal, and leave `lagb-asp-batch` (B1) in the resource group because "nothing is running on it." The next day's cost analysis still shows App Service plan compute.

Learn: "Dedicated compute tiers (Basic, Standard, Premium, PremiumV2, PremiumV3, PremiumV4): The App Service plan defines the number of VM instances that the apps are scaled to, so each VM instance is charged." Source: <https://learn.microsoft.com/azure/app-service/overview-hosting-plans>. SPEC 10.7: an empty plan still bills; B1 Linux East US is $0.017/hour (~**$0.03** for two hours). Tear down apps **and** plans in `lab-down`.

**The plausible wrong reading.** You might expect deleting the app to stop the meter. The plan owns the dedicated VM instances; until you delete or scale the plan to Free, those instances keep billing.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| F1 vs B1 vs S1 | F1: $0, no custom domains, no slots. B1: custom domain + managed cert. S1+: slots. |
| Scale up vs scale out | Up changes SKU/size. Out changes instance count. Free/Shared cannot scale out. |
| Empty plan vs deleted plan | Deleting apps leaves dedicated plan compute billing. Delete the plan (or move to F1) to stop that meter. |
| Managed cert vs F1 | Custom domains need a paid tier (custom-domain tutorial). Managed certificates need Basic+ (configure-ssl-certificate). F1 has neither. |
| Live DNS vs undelegated zone | Live path resolves on the internet. Undelegated Azure DNS shows records in portal only until NS delegation. |
| SNI vs purchased cert charges | "Server Name Indication (SNI) TLS connections are free." Purchased App Service certificates and IP-based TLS are the listed exceptions on the hosting-plans page. |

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
2. **You delete every web app on a B1 plan but leave the plan. Does dedicated compute billing stop?**
3. **Are SNI TLS connections billed hourly on App Service?**
4. **You create an Azure DNS public zone but never change registrar NS records. Will the internet resolve your records?**
5. **After you add one Allow access-restriction rule and leave unmatched as deny, can arbitrary internet clients still reach the app?**

<details>
<summary>Answers</summary>

1. No. F1 is not a paid tier, so it cannot host a custom domain; managed certificates also need Basic or higher.
2. No. Each VM instance on a dedicated plan is charged while the plan exists (Learn hosting-plans); SPEC 10.7: empty plan still bills.
3. No. Learn: "Server Name Indication (SNI) TLS connections are free."
4. No. Without NS delegation, the zone exists in Azure but the public internet does not use it. DNS pricing FAQ: ownership/delegation is required to link into the global hierarchy.
5. No. One or more rules imply deny-all at the end; clients outside the Allow CIDR get 403.

</details>

## Takeaways

- F1 is free and cannot host custom domains; B1 unlocks custom domains plus managed certs; S1 unlocks slots—and paid plans bill while they exist.
- Deleting an app does not stop a dedicated plan meter; delete the plan too.
- Live custom DNS for this course is a subdomain of `skopekreep.com`; the no-domain path uses `*.azurewebsites.net` plus optional undelegated Azure DNS practice.
- Azure DNS does not sell domains; undelegated zones are portal-visible only until NS delegation.
- Access restrictions are priority lists with an implicit deny when any rule exists.

## Exercises

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-plan-and-web-app | WRITE | S | Plan + web app (F1 default) |
| 2 | e02-scale-and-network-settings | MODIFY | S | Scale plan and access restrictions |
| 3 | e03-deployment-slots | WRITE, LAB | M | Optional S1 slots lab |
| 4 | e04-broken-slot-plan-tier | BUG | S | Slots on a plan that cannot host them |
| 5 | e05-predict-slot-swap | PREDICT | S | What moves on swap? |
| 6 | e06-custom-domain-and-managed-cert | WRITE, LAB | M | Optional B1 custom domain + managed cert (manual CNAME + asuid TXT; skopekreep live path) |
| 7 | e07-no-domain-alternative-path | PORTAL, CLI | S | Default host TLS, undelegated Azure DNS, backup via CLI |

## Drills

| # | Folder | Skill |
|---|--------|-------|
| 1 | r01-app-service-https-only | Set HTTPS-only on an App Service |
| 2 | r02-plan-scale-out-capacity | Scale out an App Service plan's capacity |
