# a13-e02-container-instance `[WRITE]` `[LAB]` (S)

## Goal

Write a Linux Azure Container Instances group named `aci-a13e02-*` that runs `mcr.microsoft.com/azuredocs/aci-helloworld` at 1 vCPU and 1.5 GB, exposes public TCP port 80, and restarts on failure.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.ContainerInstance/containerGroups` whose name starts with `aci-a13e02-`.
- `osType` is **Linux**. Image is `mcr.microsoft.com/azuredocs/aci-helloworld` (tag optional).
- Resource requests: **1** vCPU and **1.5** GB. In Bicep write `memoryInGB: json('1.5')` (a bare `1.5` is parsed as property access on `1`). Learn's CLI quickstart uses the same size. Source: <https://learn.microsoft.com/azure/container-instances/container-instances-quickstart>.
- Public IP (`ipAddress.type: Public`) with TCP port **80** on the group. The container also lists port 80. External clients need the port on both the group IP and the container. Source: <https://learn.microsoft.com/azure/container-instances/container-instances-container-groups> (Networking) and <https://learn.microsoft.com/azure/container-instances/container-instances-reference-yaml> (`ports`: "must also be set in group ipAddress property").
- `restartPolicy` is **OnFailure**. Containers restart only when the process exits nonzero; they run at least once. Source: <https://learn.microsoft.com/azure/container-instances/container-instances-restart-policy>.
- Location comes from `location`. Apply `tags: tags` (course set: `course`, `unit`, `exercise`, `expires`, `owner`).
- Do not add a PSRule suppression.

A container group is billed while it exists. Delete it when you are done. Source: <https://learn.microsoft.com/azure/container-instances/container-instances-container-groups> (the group's IP is released when the group is deleted).

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

## Lab

Optional. **Cost class:** Azure Container Instances Standard Linux vCPU + memory. Billed per second; no charge when the group is gone. Tear down the same day.

`up.bicep` deploys `aci-a13e02-*`, Linux, `mcr.microsoft.com/azuredocs/aci-helloworld`, 1 vCPU and 1.5 GB, public TCP 80, `restartPolicy: OnFailure`. There is no location override in `up.bicep`; lab-up overlays `.lab-env.json` location.

**Cost class (East US, USD, Retail Prices API, queried 2026-12-01 03:38 UTC).** Official page: [Container Instances](https://azure.microsoft.com/pricing/details/container-instances/). SPEC 10.7 lists the same 1 vCPU + 1.5 GB lab.

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| Standard Linux vCPU | `serviceName eq 'Container Instances' and armRegionName eq 'eastus' and priceType eq 'Consumption'` | Standard vCPU Duration | **$0.0405 / vCPU-hour** |
| Standard Linux memory | same query | Standard Memory Duration | **$0.00445 / GB-hour** |

| Combination | Est. |
|---|---|
| 1 vCPU + 1.5 GB, one hour | **$0.0472** (`$0.0405 + 1.5 × $0.00445`) |
| Same, two hours | **~$0.09** |
| Left 730 hours | **~$34.44** |

Tear down the same day: `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`.

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected. A02's budget must already be in place for `lab-up`.

Live deploy is `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .` after `.lab-env.json` exists and the A02 budget is in place. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure.

<details>
<summary>Hint</summary>

`Microsoft.ContainerInstance/containerGroups@2023-05-01`, name `aci-a13e02-*`, `osType: 'Linux'`, `restartPolicy: 'OnFailure'`, `ipAddress.type: 'Public'` with TCP port 80, one container image `mcr.microsoft.com/azuredocs/aci-helloworld`, `resources.requests.cpu: 1`, `memoryInGB: json('1.5')`, container port 80. `tags: tags`.

</details>
