# Notes

**Why it is correct.** StorageV2 with `publicNetworkAccess: Disabled` and `allowSharedKeyAccess: false`, blob private endpoint (`groupIds: ['blob']`), private DNS zone `privatelink.blob.core.windows.net` at `location: 'global'`, VNet link, and `privateDnsZoneGroups` on the endpoint. Empty NSG on the PE subnet. `tags: tags`.

**Numbers / SKUs.** `Standard_LRS`. Zone API `Microsoft.Network/privateDnsZones@2024-06-01`. PE API `2024-05-01`. The zone resource is one line so `#disable-next-line no-hardcoded-env-urls` covers the compiled literal `privatelink.blob.core.windows.net` (a variable or `environment().suffixes.storage` becomes an ARM expression and fails the name regex). `location: 'global'` does not trip `no-hardcoded-location` in Bicep 0.49.2.

**Alternatives.** Service endpoints (e05) still use the public endpoint. Creating a PE does not by itself block public access; `publicNetworkAccess` must be set.

**The usual mistake.** Zone location `eastus` (or the `location` param), `groupIds: ['dfs']` instead of `blob`, or omitting `privateDnsZoneGroups`.
