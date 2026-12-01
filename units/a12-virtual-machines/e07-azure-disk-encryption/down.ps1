#Requires -Version 7.4
<#
.SYNOPSIS
  Tear down the A12 e07 Azure Disk Encryption lab resource group.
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

$rgName = Get-LabResourceGroupName -Prefix $LabEnv.prefix -ExerciseId 'a12-e07-azure-disk-encryption'
if ($PSCmdlet.ShouldProcess($rgName, 'delete resource group')) {
    $null = Invoke-LabAz -Arguments @('group', 'delete', '--name', $rgName, '--yes', '--no-wait')
}
Write-Host "down.ps1: $(if ($WhatIfPreference) { "would request teardown of '$rgName'" } else { "teardown of '$rgName' was requested" }) (group delete --yes --no-wait). Confirm with: group exists --name $rgName. Key Vault is soft-deleted with purge protection: the vault cannot be purged until the 90-day retention period ends, and the name (kva12e07*) stays reserved until then. A second deploy of the same name fails with name-in-use until retention ends. The VM and disks keep billing until the group is gone; delete the same day."
