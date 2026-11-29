# Notes

**Why it is correct.** StorageV2 Standard_LRS, `tags: tags`, HTTPS, TLS 1.2, no public blobs, `allowSharedKeyAccess: false`. `networkAcls.defaultAction` Deny, `bypass` AzureServices, `ipRules` from the `allowedIps` parameter (`value` + `action: 'Allow'`).

**Numbers / SKUs.** `Standard_LRS`. API `Microsoft.Storage/storageAccounts@2023-05-01`. IPRule `value` / `action`: <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts>

**Alternatives.** A literal `ipRules` array would compile; the tests require the `allowedIps` parameter so lab IPs can change without editing the resource body.

**The usual mistake.** Leaving `defaultAction` at Allow (the IP list then does nothing) or adding VNet / service-endpoint rules (A10). Do not invent a LocalAuth suppression here; keys stay off.
