#Requires -Version 7.4
# Mint an account-key service SAS for one blob, then download with that token.
# Tests mock `az` and `Assert-LabContext`. Live commands need this exercise's lab (keys on).
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

function Invoke-CreateAndUseBlobSas {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]$LabEnv,
        [Parameter(Mandatory)][string]$AccountName,
        [Parameter(Mandatory)][string]$ContainerName,
        [Parameter(Mandatory)][string]$BlobName,
        [Parameter(Mandatory)][string]$AccountKey,
        [Parameter(Mandatory)][string]$Expiry,
        [string]$Destination = (Join-Path ([IO.Path]::GetTempPath()) 'lagb-blob.bin')
    )

    # ---- Your resources go below this line. ----
    Assert-LabContext -Scope Resource -LabEnv $LabEnv
    # Account-key service SAS (not --as-user). https://learn.microsoft.com/cli/azure/storage/blob#az-storage-blob-generate-sas
    $token = az storage blob generate-sas --account-name $AccountName --container-name $ContainerName --name $BlobName --account-key $AccountKey --expiry $Expiry --https-only --permissions r --output tsv
    # https://learn.microsoft.com/cli/azure/storage/blob#az-storage-blob-download
    az storage blob download --account-name $AccountName --container-name $ContainerName --name $BlobName --file $Destination --sas-token $token | Out-Null
}
