#Requires -Version 7.4
# Mint a read-only, HTTPS-only blob SAS that expires in one hour. Tests mock `az`.
# Live commands need the e04 lab (shared-key access on).
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

function Invoke-GenerateReadOnlyBlobSas {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]$LabEnv,
        [Parameter(Mandatory)][string]$AccountName,
        [Parameter(Mandatory)][string]$ContainerName,
        [Parameter(Mandatory)][string]$BlobName,
        [Parameter(Mandatory)][string]$AccountKey,
        [Parameter(Mandatory)][string]$Expiry
    )

    # ---- Your resources go below this line. ----
    Assert-LabContext -Scope Resource -LabEnv $LabEnv
    # https://learn.microsoft.com/cli/azure/storage/blob#az-storage-blob-generate-sas
    az storage blob generate-sas --account-name $AccountName --container-name $ContainerName --name $BlobName --account-key $AccountKey --permissions r --https-only --expiry $Expiry
}
