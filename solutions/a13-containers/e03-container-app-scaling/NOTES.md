# Notes

**Why it is correct.** Consumption environment kept. App `ca-a13e03-*` keeps the quickstart image and target port 80. `minReplicas: 0`, `maxReplicas: 5`, HTTP rule `concurrentRequests: '50'`. Min 0 allows scale-to-zero. Source: <https://learn.microsoft.com/azure/container-apps/scale-app>.

**Numbers / SKUs.** 0.25 vCPU / 0.5Gi per replica (Consumption sample size). Logs destination `none` so the lab does not create a Log Analytics workspace.

**Alternatives.** A Dedicated workload profile would add a plan-management hour meter; this exercise stays on Consumption.

**The usual mistake.** Leaving min at 1 (cannot scale to zero), setting max to 10 (the default, not 5), or putting `concurrentRequests` as an integer instead of the metadata string `'50'`.
