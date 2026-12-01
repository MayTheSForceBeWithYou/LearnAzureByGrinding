# Notes

**Why it is correct.** One Basic registry named `lagbacra13e01` plus `uniqueString`, `adminUserEnabled: false`, `publicNetworkAccess: Enabled`. The admin account is disabled by default; leave it off (`Azure.ACR.AdminUser` is Security L1). Basic has no Private Link or IP network rules, so public access Enabled is the SKU-safe default. `Azure.ACR.Firewall` applies only to Premium (`Azure.ACR.IsPremiumSKU`) and is not in `Azure.Pillar.Security.L1`. Sources: <https://learn.microsoft.com/azure/container-registry/container-registry-authentication> (Admin account) and <https://learn.microsoft.com/azure/container-registry/container-registry-skus> (SKU features and limits).

**Numbers / SKUs.** SKU Basic. API `Microsoft.ContainerRegistry/registries@2023-07-01` (still listed on the ARM template page; compiles under Bicep 0.49.2). Name 5–50 alphanumeric, no hyphen. East US Basic registry unit **$0.1666 / day** (Retail Prices API; SPEC 10.7).

**Alternatives.** Standard or Premium if you need anonymous pull, Private Link, or geo-replication. Those SKUs cost more; this exercise grades Basic.

**The usual mistake.** Enabling the admin user, setting `publicNetworkAccess: Disabled` on Basic (no private-endpoint fallback), or putting a hyphen in the registry name.
