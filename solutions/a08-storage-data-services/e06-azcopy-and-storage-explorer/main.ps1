#Requires -Version 7.4
# Copy a blob prefix with AzCopy using Entra auth only (no account key, no SAS).
# Tests mock `azcopy` and `Assert-LabContext`.
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

function Invoke-AzCopyRecursiveCopy {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]$LabEnv,
        [Parameter(Mandatory)][string]$Source,
        [Parameter(Mandatory)][string]$Destination
    )

    # ---- Your resources go below this line. ----
    Assert-LabContext -Scope Resource -LabEnv $LabEnv
    # Entra auto-login from an existing Azure CLI session (non-interactive).
    # https://learn.microsoft.com/azure/storage/common/storage-use-azcopy-authorize-azure-active-directory
    $env:AZCOPY_AUTO_LOGIN_TYPE = 'AZCLI'
    # https://learn.microsoft.com/azure/storage/common/storage-use-azcopy-blobs-copy
    azcopy copy $Source $Destination --recursive
}
