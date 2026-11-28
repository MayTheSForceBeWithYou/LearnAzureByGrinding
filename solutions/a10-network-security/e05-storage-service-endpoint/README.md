# a10-e05-storage-service-endpoint `[WRITE]` (S)

## Goal

Let only one subnet reach a storage account through the public endpoint: enable the `Microsoft.Storage` service endpoint on that subnet, and add a VNet rule on the account with `defaultAction: Deny`.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One VNet with an inline subnet that lists `serviceEndpoints` for `Microsoft.Storage`. Associate an empty NSG with that subnet.
- One `Microsoft.Storage/storageAccounts`: `StorageV2`, `lagb` prefix with no hyphen in the account name, HTTPS, TLS 1.2, `allowBlobPublicAccess` false, `allowSharedKeyAccess` false, course tags from `tags`.
- `networkAcls.defaultAction` is `Deny`. `networkAcls.virtualNetworkRules` includes that subnet.
- Learn: you enable a Virtual Network service endpoint on the subnet, then add a virtual network rule on the account; until the rule exists, requests from the subnet get 403. Source: <https://learn.microsoft.com/azure/storage/common/storage-network-security> (Virtual network rules).
- Location from `location`. No PSRule suppression.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

Subnet `serviceEndpoints: [{ service: 'Microsoft.Storage' }]`. Storage `networkAcls: { defaultAction: 'Deny', virtualNetworkRules: [{ id: subnet.id, action: 'Allow' }] }`, plus the A06 baseline (`allowSharedKeyAccess: false`, `lagb` name).

</details>
