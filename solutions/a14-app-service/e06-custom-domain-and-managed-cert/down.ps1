#Requires -Version 7.4
<#
.SYNOPSIS
  Tear down the A14 e06 B1 custom-domain lab resource group.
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

$rgName = Get-LabResourceGroupName -Prefix $LabEnv.prefix -ExerciseId 'a14-e06-custom-domain-and-managed-cert'
if ($PSCmdlet.ShouldProcess($rgName, 'delete resource group')) {
    $null = Invoke-LabAz -Arguments @('group', 'delete', '--name', $rgName, '--yes', '--no-wait')
}
Write-Host "down.ps1: $(if ($WhatIfPreference) { "would request teardown of '$rgName'" } else { "teardown of '$rgName' was requested" }) (group delete --yes --no-wait). Confirm with: group exists --name $rgName. An empty App Service plan still bills on paid SKUs; delete the same day. DNS records at your registrar are not deleted."
