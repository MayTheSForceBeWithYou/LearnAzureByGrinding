#Requires -Version 7.4
<#
.SYNOPSIS
  Tear down the A12 e06 VM-move lab source and target resource groups.
.DESCRIPTION
  lab-down.ps1 calls: & down.ps1 -LabEnv <env> -WhatIf:<bool> after Assert-LabContext.
  Never sign in and never select a subscription from this script. Honour -WhatIf. Throw on failure.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]$LabEnv
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Module LabGuard)) { throw 'down.ps1 runs only from scripts/lab/lab-down.ps1 (LabGuard is not loaded)' }

$rgName = Get-LabResourceGroupName -Prefix $LabEnv.prefix -ExerciseId 'a12-e06-move-vm-resource-group'
$targetName = "$rgName-tgt"
foreach ($name in @($rgName, $targetName)) {
    if ($PSCmdlet.ShouldProcess($name, 'delete resource group')) {
        $null = Invoke-LabAz -Arguments @('group', 'delete', '--name', $name, '--yes', '--no-wait')
    }
}
Write-Host "down.ps1: $(if ($WhatIfPreference) { "would request teardown of '$rgName' and '$targetName'" } else { "teardown of '$rgName' and '$targetName' was requested" }) (group delete --yes --no-wait). Confirm with: group exists --name $rgName. The VM and OS disk keep billing until the group that currently holds them is gone; delete the same day. After a successful move the VM sits in the target group — both groups are deleted here."
