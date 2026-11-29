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
}
