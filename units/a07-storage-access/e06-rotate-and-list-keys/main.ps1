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
}
