# a07-e02-firewall-default-allow

## What was wrong
`networkAcls.defaultAction` was `Allow` while `ipRules` listed `203.0.113.10`. An allow-list does nothing until the default is `Deny`.

## Mechanism
Storage firewall IP rules are exceptions to the default network action. With `defaultAction: 'Allow'`, unmatched public traffic is still admitted, so the IP rule is decorative. Changing the default to `Deny` means only listed IPs (plus `bypass: AzureServices`) get through. Source: <https://learn.microsoft.com/azure/storage/common/storage-network-security> (Change the default network access rule / Grant access from an internet IP range) and `networkAcls` on <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts>.

## Which tool showed it
Pester (`denies unmatched public traffic (defaultAction Deny)`). `Azure.Storage.Firewall` is a real PSRule rule (`defaultAction` equals deny) in PSRule.Rules.Azure 1.47.0 but is **not** in `Azure.Pillar.Security.L1`, so it is not in `ExpectDiagnostics`.
