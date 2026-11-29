#Requires -Version 7.4
# Show a public load balancer, its probes, and its rules. Tests mock `az` and Assert-LabContext.
# Live commands need the A11 e06 lab (optional backend VMs cost money).
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

function Invoke-TroubleshootPublicLoadBalancer {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]$LabEnv,
        [Parameter(Mandatory)][string]$ResourceGroup,
        [Parameter(Mandatory)][string]$LbName
    )

    # ---- Your resources go below this line. ----
}
