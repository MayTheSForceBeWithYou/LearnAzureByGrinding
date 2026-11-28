# a07-e06-rotate-and-list-keys

Manual rotation order from Learn: <https://learn.microsoft.com/azure/storage/common/storage-account-keys-manage> (section **Manually rotate access keys**). CLI: <https://learn.microsoft.com/cli/azure/storage/account/keys#az-storage-account-keys-renew>. Switching clients is configuration outside `az`.

## Switch clients to the secondary
Update application connection strings (and any account-key SAS consumers) to the **secondary** key (`key2`) so they no longer depend on the primary. Regenerating the key currently in use would drop clients that still hold the old value.

## Regenerate the primary
`az storage account keys renew --account-name <name> --resource-group <rg> --key primary`

## Switch clients to the new primary
Update those same connection strings to the **new primary** key so the secondary can be rotated next.

## Regenerate the secondary
`az storage account keys renew --account-name <name> --resource-group <rg> --key secondary`
