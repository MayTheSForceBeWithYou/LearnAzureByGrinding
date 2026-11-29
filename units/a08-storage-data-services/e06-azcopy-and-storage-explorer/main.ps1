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
}
