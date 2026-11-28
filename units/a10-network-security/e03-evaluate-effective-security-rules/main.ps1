#Requires -Version 7.4
# List effective NSGs on a NIC and run IP flow verify. Tests mock `az` and Assert-LabContext.
# Live commands need a running VM (money). To run this live, use the A10 r02 lab with deployTestVm=true.
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

function Invoke-EvaluateEffectiveSecurityRules {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]$LabEnv,
        [Parameter(Mandatory)][string]$ResourceGroup,
        [Parameter(Mandatory)][string]$NicName,
        [Parameter(Mandatory)][string]$VmName,
        [Parameter(Mandatory)][string]$Local,
        [Parameter(Mandatory)][string]$Remote,
        [Parameter(Mandatory)][string]$Direction,
        [Parameter(Mandatory)][string]$Protocol
    )

    # ---- Your resources go below this line. ----
}
