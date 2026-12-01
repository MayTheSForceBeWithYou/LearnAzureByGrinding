# Notes

**Why it is correct.** One Basic registry named `lagbacra13e01` plus `uniqueString`, `adminUserEnabled: false`, `publicNetworkAccess: Enabled`. Admin user is disabled by default; leave it off. Basic has no Private Link or IP network rules, so public access Enabled is the SKU-safe default. Sources: <https://learn.microsoft.com/azure/container-registry/container-registry-authentication> and <https://learn.microsoft.com/azure/container-registry/container-registry-skus>.

**Numbers / SKUs.** SKU Basic. API `Microsoft.ContainerRegistry/registries@2023-07-01`. Name 5–50 alphanumeric, no hyphen.

**Alternatives.** Standard or Premium if you need anonymous pull, Private Link, or geo-replication. Those SKUs cost more; this exercise grades Basic.

**The usual mistake.** Enabling the admin user, setting `publicNetworkAccess: Disabled` on Basic (no private-endpoint fallback), or putting a hyphen in the registry name.
