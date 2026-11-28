#Requires -Version 7.4
# Read effective routes and next hop for a NIC/VM. Tests mock `az` and Assert-LabContext.
# Live commands need a running VM (money). A15 goes deeper. To run this live, use the A10 r02 lab with deployTestVm=true.
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

function Invoke-TroubleshootConnectivity {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]$LabEnv,
        [Parameter(Mandatory)][string]$ResourceGroup,
        [Parameter(Mandatory)][string]$NicName,
        [Parameter(Mandatory)][string]$VmName,
        [Parameter(Mandatory)][string]$SourceIp,
        [Parameter(Mandatory)][string]$DestIp
    )

    # ---- Your resources go below this line. ----
}
