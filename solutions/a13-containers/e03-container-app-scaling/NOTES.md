# Notes

**Why it is correct.** Consumption environment kept. App `ca-a13e03-*` keeps the quickstart image, target port 80, and `identity.type: SystemAssigned` (`Azure.ContainerApp.ManagedIdentity` is Security L1). `minReplicas: 0`, `maxReplicas: 5`, HTTP rule `concurrentRequests: '50'`. Min 0 allows scale-to-zero. Learn: when concurrent HTTP requests exceed `concurrentRequests`, the app adds another replica up to `maxReplicas`. Source: <https://learn.microsoft.com/azure/container-apps/scale-app> (Scale definition; HTTP).

**Numbers / SKUs.** 0.25 vCPU / 0.5Gi per replica (Consumption sample size). Logs destination `none` so the lab does not create a Log Analytics workspace. API `Microsoft.App/containerApps@2024-03-01` (still listed; compiles under Bicep 0.49.2). Max replica default is **10** (Learn Scale definition table). East US Consumption typically **$0** inside the monthly free grant (SPEC 10.7).

**Alternatives.** A Dedicated workload profile would add a plan-management hour meter; this exercise stays on Consumption.

**The usual mistake.** Leaving min at 1 (cannot scale to zero), setting max to 10 (the default, not 5), or putting `concurrentRequests` as an integer instead of the metadata string `'50'`.
