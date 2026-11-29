#Requires -Version 7.4
# List storage account keys, then rotate them in Learn's documented order.
# Tests mock `az` and `Assert-LabContext`. Live commands need the e04 lab (shared-key access on).
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

function Invoke-RotateStorageAccountKeys {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]$LabEnv,
        [Parameter(Mandatory)][string]$AccountName,
        [Parameter(Mandatory)][string]$ResourceGroup
    )

    # ---- Your resources go below this line. ----
    Assert-LabContext -Scope Resource -LabEnv $LabEnv
    # https://learn.microsoft.com/cli/azure/storage/account/keys#az-storage-account-keys-list
    az storage account keys list --account-name $AccountName --resource-group $ResourceGroup | Out-Null
    # Learn order: switch clients to secondary (ANSWER.md), renew primary, switch back, renew secondary.
    # https://learn.microsoft.com/azure/storage/common/storage-account-keys-manage
    # https://learn.microsoft.com/cli/azure/storage/account/keys#az-storage-account-keys-renew
    az storage account keys renew --account-name $AccountName --resource-group $ResourceGroup --key primary | Out-Null
    az storage account keys renew --account-name $AccountName --resource-group $ResourceGroup --key secondary | Out-Null
}
