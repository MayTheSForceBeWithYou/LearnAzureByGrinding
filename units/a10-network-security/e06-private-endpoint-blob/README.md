# a10-e06-private-endpoint-blob `[WRITE]` (M)

## Goal

Reach blob over a private IP: a storage account with public network access disabled, a blob private endpoint, and the `privatelink.blob.core.windows.net` private DNS zone wired to the VNet.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.Storage/storageAccounts`: `StorageV2`, `lagb` prefix with no hyphen, HTTPS, TLS 1.2, `allowBlobPublicAccess` false, `allowSharedKeyAccess` false, `publicNetworkAccess: Disabled`, course tags from `tags`.
- One `Microsoft.Network/privateEndpoints` whose `groupIds` is `['blob']` and whose `privateLinkServiceConnections` target that account. Put it on a subnet of a VNet that has an empty NSG.
- One `Microsoft.Network/privateDnsZones` named `privatelink.blob.core.windows.net` with `location: 'global'`.
- A `virtualNetworkLinks` child linking that zone to the VNet, and a `privateDnsZoneGroups` child on the private endpoint.
- Learn: blob's private-link zone is `privatelink.blob.core.windows.net` (target sub-resource `blob`). Creating a private endpoint does not by itself block the public endpoint; set the firewall / `publicNetworkAccess` yourself. Sources: <https://learn.microsoft.com/azure/storage/common/storage-private-endpoints> (Creating a private endpoint; DNS changes table).
- Location from `location` except the DNS zone (`global`). No PSRule suppression.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

Storage `publicNetworkAccess: 'Disabled'`. PE `groupIds: ['blob']`. Zone name `privatelink.blob.core.windows.net`, `location: 'global'`. Child `virtualNetworkLinks` and `privateDnsZoneGroups` with `privateDnsZoneConfigs` pointing at the zone.

</details>
