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
}
