# a13-e06-portal-provision-and-scale-containers

Portal evidence only. Do not treat this as live output from a billed subscription.

## Registry in the portal
Create a resource → Infrastructure services → Container Registry → Create (or search Container registries). Basics: subscription, resource group, Registry name `lagbacra13e06` plus a unique suffix (5–50 alphanumeric, no hyphen), Pricing plan **Basic**. Leave the admin user off; the admin account is disabled by default. Sources: <https://learn.microsoft.com/azure/container-registry/container-registry-get-started-portal> (Create a container registry) and <https://learn.microsoft.com/azure/container-registry/container-registry-authentication> (Admin account).

## Container instance in the portal
Create a resource → Containers → Container Instances. Basics: resource group, Container name `aci-a13e06-*`, Image source (Quickstart images or Other), then Networking for the DNS label / public IP. Source: <https://learn.microsoft.com/azure/container-instances/container-instances-quickstart-portal>.

## Container app in the portal
Search Container Apps → Create → Container App. Basics: name `ca-a13e06-*`, Container Apps environment (create or default), Deployment source Container image. Container tab: Use quickstart image. Source: <https://learn.microsoft.com/azure/container-apps/quickstart-portal>.

## ACI size
On the Container Instances Basics (or Size) blade, set vCPU and memory. Those requests are the resources ACI allocates and bills. Source: <https://learn.microsoft.com/azure/container-instances/container-instances-container-groups> (Resource allocation).

## Container Apps scale
Container app → Application → Scale (or Scale and replicas) → Edit and deploy → Scale tab: min and max replica range, then Add → Type HTTP Scaling → Concurrent requests. Source: <https://learn.microsoft.com/azure/container-apps/scale-app> and <https://learn.microsoft.com/azure/container-apps/tutorial-scaling>.

## Cost
ACR Basic is **$0.1666 / day** (daily meter; tear down the same day). ACI Standard Linux is **$0.0405 / vCPU-hour + $0.00445 / GB-hour** (~$0.09 for 2 hours at 1 vCPU + 1.5 GB). Container Apps Consumption is typically **$0** inside the monthly free grant; scale-to-zero is $0 usage. SPEC 10.7 and Retail Prices API 2026-12-01 03:38 UTC, East US, USD.
