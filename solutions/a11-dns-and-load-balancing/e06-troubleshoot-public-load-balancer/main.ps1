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
    Assert-LabContext -Scope Resource -LabEnv $LabEnv
    # https://learn.microsoft.com/cli/azure/network/lb#az-network-lb-show
    # Flags: -g / --resource-group, -n / --name. Example: az network lb show -g MyResourceGroup -n MyLb
    az network lb show -g $ResourceGroup -n $LbName | Out-Null
    # https://learn.microsoft.com/cli/azure/network/lb/probe#az-network-lb-probe-list
    # Flags: -g, --lb-name. Example: az network lb probe list -g MyResourceGroup --lb-name MyLb
    az network lb probe list -g $ResourceGroup --lb-name $LbName | Out-Null
    # https://learn.microsoft.com/cli/azure/network/lb/rule#az-network-lb-rule-list
    # Flags: -g, --lb-name. Example: az network lb rule list -g MyResourceGroup --lb-name MyLb
    az network lb rule list -g $ResourceGroup --lb-name $LbName | Out-Null
}
