# a07-e01-storage-ip-firewall `[WRITE]` `[CLI]` (S)

## Goal

Author a storage account whose firewall denies public traffic except the IPv4 addresses in `allowedIps`, and confirm the result with two CLI queries. Write `ANSWER.md`.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- The compiled template contains one `Microsoft.Storage/storageAccounts` (`StorageV2`, `Standard_LRS`, `lagb` prefix with no hyphen, course tags from the `tags` parameter, HTTPS, TLS 1.2, `allowBlobPublicAccess` false, `allowSharedKeyAccess` false).
- `networkAcls.defaultAction` is `Deny`. `networkAcls.ipRules` is built from the `allowedIps` parameter. `networkAcls.bypass` includes `AzureServices`.
- Do not add a PSRule suppression. Do not add VNet / service-endpoint rules (those wait until A10).

Sources: <https://learn.microsoft.com/azure/storage/common/storage-network-security> (section **Change the default network access rule** / **Grant access from an internet IP range**) and the `networkAcls` object on <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts>.

## CLI confirmation (not graded live)

After you write the template, record the two confirmation commands under the required headings. Do not paste live output; this is not a fixture capture. The commands are:

- `az storage account network-rule list --account-name <name> --resource-group <rg>` — <https://learn.microsoft.com/cli/azure/storage/account/network-rule#az-storage-account-network-rule-list>
- `az storage account show --name <name> --resource-group <rg> --query networkRuleSet` — `az storage account show` plus the global `--query` at <https://learn.microsoft.com/cli/azure/storage/account#az-storage-account-show>. The CLI property is `networkRuleSet` (ARM uses `networkAcls`).

Required `ANSWER.md` headings (exact lines):

- `## network-rule list`
- `## networkRuleSet`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

`properties.networkAcls` with `defaultAction: 'Deny'`, `bypass: 'AzureServices'`, and `ipRules` from `allowedIps` (each rule `value` is one array element). `tags: tags`. `allowSharedKeyAccess: false`.

</details>
