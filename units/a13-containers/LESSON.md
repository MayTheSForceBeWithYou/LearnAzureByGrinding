# A13: Container Registry, Instances, and Apps

## Advance organizer

You have deployed VMs and networks. This unit teaches Azure containers as named on AZ-104: Azure Container Registry (ACR), Azure Container Instances (ACI), and Azure Container Apps—sizing, scaling, and the portal path the exam heading calls out. After this unit you can declare registry, ACI, and Container Apps resources in Bicep, scale replicas or CPU/memory without confusing the three products, and tear paid meters down the same day.

You must already know: **A00**, **A01**, **A02**, and **A09** (enough networking to place a private pull later).

After this unit you can:
- Create an ACR Basic registry and state its daily meter
- Provision an ACI container group with CPU, memory, ports, and restart policy
- Provision a Container Apps environment and app with min/max replicas
- Contrast ACI billing (per second while running) with Container Apps Consumption (free grant + scale-to-zero)
- Follow the portal provisioning and scaling walkthrough alongside the Bicep exercises

## Foundations

### Azure Container Registry

ACR is a private Docker/OCI registry. Learn: "Create and maintain Azure container registries to store and manage your container images and related artifacts." Source: <https://learn.microsoft.com/azure/container-registry/container-registry-intro>. SKUs: Basic, Standard, Premium. Basic is "A cost-optimized entry point for developers learning about Azure Container Registry." Source: <https://learn.microsoft.com/azure/container-registry/container-registry-skus>. Basic includes 10 GiB storage; geo-replication and private link need Premium.

```bicep
param location string = resourceGroup().location

resource acr 'Microsoft.ContainerRegistry/registries@2025-11-01' = {
  name: 'lagbacrbatchdemo'
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    adminUserEnabled: false
  }
}
```

API version from the current [ACR registries Bicep reference](https://learn.microsoft.com/azure/templates/microsoft.containerregistry/registries) (an API version listed on the current Learn reference: `2025-11-01`). Labs still prefer ACR **Basic** for cost (SPEC 10.7); this snippet uses Standard so it is not a copy of the Basic lab shape. The admin user is a shared password—leave it off (`adminUserEnabled: false`).

**Cost (SPEC 10.7):** ACR Basic is about **$0.1666/day** (~$5/month) plus extra storage beyond the included 10 GB. The meter is daily—create and delete on the same calendar day is still about one day (~**$0.17**). Tear the registry down the same day. Cite also [Container Registry pricing](https://azure.microsoft.com/pricing/details/container-registry/).

### Azure Container Instances

ACI runs containers without a cluster. "Azure Container Instances offers the fastest and simplest way to run Linux or Windows containers in Azure, without having to manage any virtual machines and without having to adopt a higher-level service." Source: <https://learn.microsoft.com/azure/container-instances/container-instances-overview>. You set exact CPU and memory; "You pay based on what you need and get billed by the second, so you can fine-tune your spending based on actual need." Source: <https://learn.microsoft.com/azure/container-instances/container-instances-overview>. Public FQDN form is `customlabel.<region>.azurecontainer.io`. You declare ports and a restart policy on the container group.

```bicep
param location string = resourceGroup().location

resource aci 'Microsoft.ContainerInstance/containerGroups@2026-07-01' = {
  name: 'lagb-aci-batch'
  location: location
  properties: {
    osType: 'Linux'
    restartPolicy: 'Never'
    ipAddress: {
      type: 'Public'
      ports: [
        {
          port: 9090
          protocol: 'TCP'
        }
      ]
    }
    containers: [
      {
        name: 'edgeweb'
        properties: {
          image: 'mcr.microsoft.com/oss/nginx/nginx:1.21'
          ports: [
            {
              port: 9090
              protocol: 'TCP'
            }
          ]
          resources: {
            requests: {
              cpu: json('0.75')
              memoryInGB: json('2.0')
            }
          }
          environmentVariables: [
            {
              name: 'SERVICE_ROLE'
              value: 'edge'
            }
          ]
        }
      }
    ]
  }
}
```

API version from the current [ACI containerGroups Bicep reference](https://learn.microsoft.com/azure/templates/microsoft.containerinstance/containergroups) (an API version listed on the current Learn reference: `2026-07-01`).

**Cost (SPEC 10.7 East US):** $0.0405/vCPU-hour + $0.00445/GB-hour. Est. **~$0.09** for a two-hour lab at the table's representative ACI size. Bill only while the group exists; no charge after delete. Cite also [Container Instances pricing](https://azure.microsoft.com/pricing/details/container-instances/).

### Azure Container Apps

Container Apps is a serverless container platform with environments, apps, revisions, and KEDA-based scale rules. "Azure Container Apps is a serverless platform for running containerized applications without managing the underlying infrastructure." Source: <https://learn.microsoft.com/azure/container-apps/overview>. Overview feature list: "Autoscale your apps based on any KEDA-supported scale trigger. Most applications can scale to zero." Scale docs: "As a container app revision scales out, the platform creates new instances of the revision on demand. These instances are known as replicas." And: "To support this scaling behavior, Azure Container Apps uses KEDA (Kubernetes Event-driven Autoscaling)." Source: <https://learn.microsoft.com/azure/container-apps/scale-app>. Set `minReplicas` / `maxReplicas` per revision; which rule kinds allow zero is on that scale page (and its footnotes)—no replica formula beyond what Learn states.

```bicep
param location string = resourceGroup().location

resource env 'Microsoft.App/managedEnvironments@2026-07-01' = {
  name: 'lagb-cae-batch'
  location: location
  properties: {
    zoneRedundant: false
  }
}

resource app 'Microsoft.App/containerApps@2026-07-01' = {
  name: 'lagb-ca-batch'
  location: location
  properties: {
    managedEnvironmentId: env.id
    configuration: {
      ingress: {
        external: true
        targetPort: 3000
        transport: 'auto'
      }
    }
    template: {
      containers: [
        {
          name: 'api'
          image: 'mcr.microsoft.com/oss/nginx/nginx:1.21'
          env: [
            {
              name: 'RUN_PROFILE'
              value: 'demo'
            }
          ]
          resources: {
            cpu: json('0.5')
            memory: '1Gi'
          }
        }
      ]
      scale: {
        minReplicas: 0
        maxReplicas: 8
      }
    }
  }
}
```

API versions from the current [Container Apps](https://learn.microsoft.com/azure/templates/microsoft.app/containerapps) and [managedEnvironments](https://learn.microsoft.com/azure/templates/microsoft.app/managedenvironments) Bicep references (an API version listed on the current Learn reference: `2026-07-01`).

**Cost (SPEC 10.7):** Consumption active vCPU ~$0.0864/hour, memory ~$0.0108/GiB-hour, requests $0.40/million. Monthly free grant: 180,000 vCPU-seconds, 360,000 GiB-seconds, 2 million requests. Scale-to-zero is $0. A short lab inside the grant is **typically $0**; beyond the grant, SPEC estimates **~$0.18** for a two-hour active run at the table's Consumption example size. Prefer Consumption inside the grant; tear environments down when finished. Cite also [Container Apps pricing](https://azure.microsoft.com/pricing/details/container-apps/).

### Portal path and sizing/scaling

The exam sub-heading says provision and manage containers **in the Azure portal**. Bicep still declares the same resource types so you see both. In the portal you create ACR, then an ACI group (CPU, memory, ports, restart policy), then a Container Apps environment and app (replica limits and HTTP scale rules). Scaling ACI means changing CPU/memory or redeploying the group; scaling Container Apps means changing min/max replicas and KEDA rules as Learn documents them. Do not claim retirement or removal of a container service without a cited Learn or pricing source.

## Worked example: ACR SKU when you need geo-replication or private endpoints

You need one registry name that serves images from more than one Azure region, or you must restrict data-plane access with private endpoints. You open the portal on an existing **Basic** registry and look for geo-replication and private link.

Learn's Premium description: "Premium adds features such as geo-replication for high availability through managing a single registry across multiple regions, private link with private endpoints to restrict access to the registry, and higher API concurrency and bandwidth throughput for large-scale concurrent deployments." Source: <https://learn.microsoft.com/azure/container-registry/container-registry-skus>. The SKU feature table lists **Private link with private endpoints** and **Geo-replication** as **N/A** for Basic and Standard, **Supported** for Premium only. Same page. You change the registry SKU to Premium (or create Premium from the start) before those features appear.

**The plausible wrong reading.** You might expect Basic to be enough and that you can "add geo-replication later" without leaving Basic. Geo-replication and private endpoints are Premium features; staying on Basic never unlocks them.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| ACR vs ACI vs Container Apps | Registry stores images. ACI runs a group. Container Apps runs revisions with KEDA scale in an environment. |
| ACI restart vs Container Apps replicas | Restart policy restarts exited containers in one group. Replica min/max adds or removes instances. |
| Daily ACR vs per-second ACI | ACR Basic bills a daily registry unit while it exists. ACI bills CPU/memory only while the group exists. |
| Scale-to-zero vs always-on | Container Apps replica limits and KEDA rules decide scale-in; Consumption scale-to-zero is $0 (SPEC 10.7). Read the scale-app page for which rule kinds allow zero. |
| Portal vs Bicep | Same ARM resources; portal is the exam-named path; Bicep is how this course pins structure. |

## Official docs

These are reference, not the reading. The lesson is the reading; the links are where you go to confirm or go deeper.

- [ACR introduction](https://learn.microsoft.com/azure/container-registry/container-registry-intro)
- [ACR SKUs](https://learn.microsoft.com/azure/container-registry/container-registry-skus)
- [ACI overview](https://learn.microsoft.com/azure/container-instances/container-instances-overview)
- [Container Apps overview](https://learn.microsoft.com/azure/container-apps/overview)
- [Set scaling rules](https://learn.microsoft.com/azure/container-apps/scale-app)
- [Container Registry pricing](https://azure.microsoft.com/pricing/details/container-registry/)
- [Container Instances pricing](https://azure.microsoft.com/pricing/details/container-instances/)
- [Container Apps pricing](https://azure.microsoft.com/pricing/details/container-apps/)

## Check yourself

1. **Does deleting an ACR Basic registry at 23:00 the same day it was created avoid the daily meter entirely?**
2. **After an ACI container group is deleted, do CPU and memory meters keep accruing?**
3. **Must you adopt AKS (or another orchestrator) before ACI will run a Linux container?**
4. **Which product stores images for later pull: ACR, ACI, or Container Apps?**
5. **Does Container Apps Consumption bill while a revision is at zero replicas (scale-to-zero)?**

<details>
<summary>Answers</summary>

1. No. SPEC 10.7: daily meter—same-calendar-day create-and-delete is still about one day (~$0.17).
2. No. ACI bills per second while the group exists; once gone, that meter stops.
3. No. ACI runs containers without managing VMs and without adopting a higher-level service (Learn overview).
4. ACR. ACI and Container Apps run containers; they are not the registry product.
5. No. SPEC 10.7: scale-to-zero is $0 on Consumption.

</details>

## Takeaways

- ACR Basic is a daily bill; tear it down the same day you finish the lab.
- ACI sizes CPU/memory exactly and bills per second while the group exists.
- Container Apps scales with KEDA replicas inside an environment; prefer Consumption inside the monthly free grant.
- Portal and Bicep describe the same resources; the exam names the portal path.
- Never leave an ACR, ACI group, or Container Apps environment running overnight after a short lab.

## Exercises

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-container-registry | WRITE, LAB | S | Optional ACR Basic lab (same-day teardown) |
| 2 | e02-container-instance | WRITE, LAB | S | Optional ACI lab |
| 3 | e03-container-app-scaling | MODIFY, LAB | S | Optional Container Apps scale lab |
| 4 | e04-broken-aci-ports | BUG | S | Published port does not match the process |
| 5 | e05-predict-container-scaling | PREDICT | S | How many replicas, and why? |
| 6 | e06-portal-provision-and-scale-containers | PORTAL | M | Portal provision and scale walkthrough |

## Drills

| # | Folder | Skill |
|---|--------|-------|
| 1 | r01-aci-environment-variable | Add an environment variable to an ACI container |
| 2 | r02-container-app-replica-limits | Set Container Apps min and max replica limits |
