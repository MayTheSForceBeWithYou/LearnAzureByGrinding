# a13-e06-portal-provision-and-scale-containers `[PORTAL]` (M)

## Goal

In the Azure portal, provision a Basic registry, an ACI group, and a Container App, then record how you sized the ACI group and how you set Container Apps replica limits. Write `ANSWER.md`. Do not change `main.bicep`.

The exam names this skill "in the Azure portal." Bicep for the same resources lives in e01–e03. This folder has **no lab script**; optional live labs are those three exercises.

Use these names if you create resources: registry `lagbacra13e06*` (5–50 alphanumeric, no hyphen), group `aci-a13e06-*`, app `ca-a13e06-*`. Tear anything you create down the same day.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Under **Registry in the portal**, name the blades (Create a resource → Container Registry, or search Container registries) and the Basics values you would set: subscription, resource group, registry name `lagbacra13e06*`, **Basic** pricing plan, admin user left off. Source: <https://learn.microsoft.com/azure/container-registry/container-registry-get-started-portal>.
- Under **Container instance in the portal**, name Create a resource → Containers → Container Instances, image source, and Networking. Source: <https://learn.microsoft.com/azure/container-instances/container-instances-quickstart-portal>.
- Under **Container app in the portal**, name search Container Apps → Create → Container App, Basics (environment), and Container (quickstart image). Source: <https://learn.microsoft.com/azure/container-apps/quickstart-portal>.
- Under **ACI size**, say where the portal sets vCPU and memory (Basics / Size) and that those requests are what ACI bills. Source: <https://learn.microsoft.com/azure/container-instances/container-instances-container-groups> (Resource allocation).
- Under **Container Apps scale**, say Application → Scale (or Scale and replicas) → Edit and deploy → Scale tab: min/max replicas and Add → HTTP Scaling → Concurrent requests. Source: <https://learn.microsoft.com/azure/container-apps/scale-app> (HTTP, azure-portal pivot) and <https://learn.microsoft.com/azure/container-apps/tutorial-scaling> (View scaling in Azure portal).
- Under **Cost**, copy the class of each resource from the table below. Do not invent a different price.
- Do not invent CLI or portal JSON. Do not change `main.bicep`.
- Do not enable the ACR admin user unless a heading asks you to say that it stays off.

Required `ANSWER.md` headings (exact lines):

- `## Registry in the portal`
- `## Container instance in the portal`
- `## Container app in the portal`
- `## ACI size`
- `## Container Apps scale`
- `## Cost`

## Cost facts (East US, USD)

From SPEC 10.7 and the Retail Prices API queried **2026-12-01 03:38 UTC** (`currencyCode=USD`). Official pages: [Container Registry](https://azure.microsoft.com/pricing/details/container-registry/), [Container Instances](https://azure.microsoft.com/pricing/details/container-instances/), [Container Apps](https://azure.microsoft.com/pricing/details/container-apps/).

| Resource | Meter | Rate | Lab note |
|---|---|---|---|
| ACR Basic | Basic Registry Unit | **$0.1666 / day** | Daily meter: same-day create-and-delete is still about one day. Tear down the same day. |
| ACI Standard Linux | vCPU **$0.0405 / hour** + memory **$0.00445 / GB-hour** | **~$0.09** for 2 hours at 1 vCPU + 1.5 GB | Billed per second; $0 when the group is gone. |
| Container Apps Consumption | Active vCPU **$0.000024 / second**; memory **$0.000003 / GiB-second**; requests **$0.40 / million** | **Typically $0** inside the monthly free grant (180,000 vCPU-seconds, 360,000 GiB-seconds, 2 million requests) | Scale-to-zero is $0 usage. No Dedicated profile (that adds a management-hour meter). |

If you actually create the three resources, delete the resource group the same day. ACR's daily meter is the one that still bills after a short session.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work (`ANSWER.md` headings). `verify-all.ps1` is the author tool; an untouched `[PORTAL]` starter is supposed to **pass** it (docs/AUTHORING-INFRA.md, section 7 "verify-all rules").
