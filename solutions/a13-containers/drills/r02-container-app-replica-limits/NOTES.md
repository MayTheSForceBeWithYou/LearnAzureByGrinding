# Notes

**Why it is correct.** App on the given Consumption environment with `minReplicas: 1` and `maxReplicas: 3`, plus `identity.type: SystemAssigned` (`Azure.ContainerApp.ManagedIdentity` is Security L1) and `allowInsecure: false` (`Azure.ContainerApp.Insecure` is also L1). Min 1 keeps a replica running. Source: <https://learn.microsoft.com/azure/container-apps/scale-app>.

**Numbers / SKUs.** min 1, max 3. 0.25 vCPU / 0.5Gi. API `Microsoft.App/containerApps@2024-03-01`.

**Alternatives.** Min 0 would allow scale-to-zero; this drill grades a floor of 1.

**The usual mistake.** Editing the environment instead of the app, omitting the managed identity, or setting only max.
