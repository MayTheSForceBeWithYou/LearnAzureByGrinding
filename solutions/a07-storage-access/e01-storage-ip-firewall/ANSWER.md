# a07-e01-storage-ip-firewall

Commands only. This is not a live capture; do not paste invented CLI output.

## network-rule list
`az storage account network-rule list --account-name <name> --resource-group <rg>`

Source: <https://learn.microsoft.com/cli/azure/storage/account/network-rule#az-storage-account-network-rule-list>

## networkRuleSet
`az storage account show --name <name> --resource-group <rg> --query networkRuleSet`

The CLI property is `networkRuleSet` (ARM uses `networkAcls`). Source: <https://learn.microsoft.com/cli/azure/storage/account#az-storage-account-show>
