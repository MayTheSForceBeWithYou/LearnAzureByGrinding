#Requires -Version 7.4
# Read effective routes and next hop for a NIC/VM. Tests mock `az` and Assert-LabContext.
# Live commands need a running VM (money). A15 goes deeper. To run this live, use the A10 e03 lab with deployTestVm=true.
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
    Assert-LabContext -Scope Resource -LabEnv $LabEnv
    # https://learn.microsoft.com/cli/azure/network/nic#az-network-nic-show-effective-route-table
    # Flags: -g / --resource-group, -n / --name. Example: az network nic show-effective-route-table -g MyResourceGroup -n MyNic
    az network nic show-effective-route-table -g $ResourceGroup -n $NicName | Out-Null
    # https://learn.microsoft.com/cli/azure/network/watcher#az-network-watcher-show-next-hop
    # Required: --dest-ip, --source-ip, --vm. -g required when --vm is a name. Optional --nic.
    az network watcher show-next-hop --dest-ip $DestIp --source-ip $SourceIp --vm $VmName -g $ResourceGroup | Out-Null
}
