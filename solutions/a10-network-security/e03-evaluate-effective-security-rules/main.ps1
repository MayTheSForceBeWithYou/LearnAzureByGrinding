#Requires -Version 7.4
# List effective NSGs on a NIC and run IP flow verify. Tests mock `az` and Assert-LabContext.
# Live commands need a running VM (money). To run this live, use the A10 e03 lab with deployTestVm=true.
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
    Assert-LabContext -Scope Resource -LabEnv $LabEnv
    # https://learn.microsoft.com/cli/azure/network/nic#az-network-nic-list-effective-nsg
    # Flags: -g / --resource-group, -n / --name. Example: az network nic list-effective-nsg -g MyResourceGroup -n MyNic
    az network nic list-effective-nsg -g $ResourceGroup -n $NicName | Out-Null
    # https://learn.microsoft.com/cli/azure/network/watcher#az-network-watcher-test-ip-flow
    # Required: --direction {Inbound,Outbound}, --local, --protocol {TCP,UDP}, --remote, --vm. Optional --nic, -g.
    az network watcher test-ip-flow --direction $Direction --local $Local --protocol $Protocol --remote $Remote --vm $VmName -g $ResourceGroup | Out-Null
}
