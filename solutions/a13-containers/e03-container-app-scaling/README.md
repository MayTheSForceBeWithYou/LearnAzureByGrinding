# a13-e03-container-app-scaling `[MODIFY]` `[LAB]` (S)

## Goal

Change the existing Container App so it can scale to zero, cap at five replicas, and add an HTTP scale rule with `concurrentRequests` 50.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

The starter already ships a complete Consumption environment `cae-a13e03-*` and app `ca-a13e03-*` on image `mcr.microsoft.com/k8se/quickstart:latest`, target port 80. Change the existing `properties.template.scale` object in that template. Do not replace the environment or the app.

## Constraints

- Keep `Microsoft.App/managedEnvironments` and `Microsoft.App/containerApps`. Names stay `cae-a13e03-*` and `ca-a13e03-*`.
- `minReplicas` is **0**. `maxReplicas` is **5**.
- One HTTP scale rule whose `http.metadata.concurrentRequests` is **50** (string `'50'` in the metadata object).
- Keep the quickstart image and ingress target port **80**. Do not switch to a Dedicated workload profile.
- Keep `identity.type: 'SystemAssigned'` (Security L1 `Azure.ContainerApp.ManagedIdentity`).
- Do not add a PSRule suppression.

Min 0 allows scale-to-zero; you are not billed usage when no replicas run. Set min to 1 or higher if a replica must always run. When concurrent HTTP requests exceed `concurrentRequests`, the app adds another replica, up to `maxReplicas`. Sources: <https://learn.microsoft.com/azure/container-apps/scale-app> (Scale definition; HTTP) and <https://learn.microsoft.com/azure/container-apps/billing> (Consumption plan; No replicas are running).

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

## Lab

Optional. **Cost class:** Azure Container Apps Consumption. Prefer this lab inside the monthly free grant (180,000 vCPU-seconds, 360,000 GiB-seconds, 2 million requests per subscription). Scale-to-zero is $0 usage. No Dedicated workload profile (that adds a plan-management hour meter). Source: <https://learn.microsoft.com/azure/container-apps/billing>.

`up.bicep` deploys `cae-a13e03-*` and `ca-a13e03-*` already at min 0 / max 5 with the HTTP rule at 50, logs destination `none` (no Log Analytics workspace). There is no location override in `up.bicep`; lab-up overlays `.lab-env.json` location.

**Cost class (East US, USD, Retail Prices API, queried 2026-12-01 03:38 UTC).** Official page: [Container Apps](https://azure.microsoft.com/pricing/details/container-apps/). SPEC 10.7.

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| Active vCPU | `serviceName eq 'Azure Container Apps' and (armRegionName eq 'eastus' or armRegionName eq 'Global')` | Standard vCPU Active Usage | **$0.000024 / second** (~$0.0864 / hour) |
| Active memory | same query | Standard Memory Active Usage | **$0.000003 / GiB-second** (~$0.0108 / GiB-hour) |
| Requests | same query | Standard Requests | **$0.40 / million** |

| Combination | Est. |
|---|---|
| Short lab inside the monthly free grant, min replicas 0 | **Typically $0** |
| 2 hours at 1 vCPU + 0.5 GiB active, beyond the grant | **~$0.18** |

Tear down the same day: `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`.

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected. A02's budget must already be in place for `lab-up`.

Live deploy is `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .` after `.lab-env.json` exists and the A02 budget is in place. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure.

<details>
<summary>Hint</summary>

On `properties.template.scale`: `minReplicas: 0`, `maxReplicas: 5`, and `rules` with `http.metadata.concurrentRequests: '50'`. Keep `workloadProfileName: 'Consumption'`. Learn HTTP rule shape: <https://learn.microsoft.com/azure/container-apps/scale-app>.

</details>
