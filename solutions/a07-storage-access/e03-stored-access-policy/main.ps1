#Requires -Version 7.4
# Create a stored access policy on a blob container, then mint a service SAS bound to that policy.
# Tests mock `az` and `Assert-LabContext`. Live commands need the e04 lab (shared-key access on).
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

function Invoke-StoredAccessPolicySas {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]$LabEnv,
        [Parameter(Mandatory)][string]$AccountName,
        [Parameter(Mandatory)][string]$ContainerName,
        [Parameter(Mandatory)][string]$PolicyName,
        [Parameter(Mandatory)][string]$AccountKey,
        [string]$Permissions = 'r',
        [Parameter(Mandatory)][string]$Expiry
    )

    # ---- Your resources go below this line. ----
    Assert-LabContext -Scope Resource -LabEnv $LabEnv
    # https://learn.microsoft.com/cli/azure/storage/container/policy#az-storage-container-policy-create
    az storage container policy create --account-name $AccountName --container-name $ContainerName --name $PolicyName --permissions $Permissions --expiry $Expiry --account-key $AccountKey | Out-Null
    # https://learn.microsoft.com/cli/azure/storage/container#az-storage-container-generate-sas
    az storage container generate-sas --account-name $AccountName --container-name $ContainerName --policy-name $PolicyName --account-key $AccountKey
}
