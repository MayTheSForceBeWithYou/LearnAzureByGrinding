#Requires -Version 7.4
<#
.SYNOPSIS
  Tear down the A16 e05 Backup lab resource group after printing vault soft-delete warnings.
.DESCRIPTION
  lab-down.ps1 calls: & down.ps1 -LabEnv <env> -WhatIf:<bool> after Assert-LabContext.
  Never sign in and never select a subscription from this script. Honour -WhatIf. Throw on failure.
  This script replaces default lab-down for this folder, so it must print Recovery Services
  vault soft-delete warnings itself (via Remove-LabResourceGroup / Get-SoftDeleteWarnings).
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]$LabEnv
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Module LabGuard)) { throw 'down.ps1 runs only from scripts/lab/lab-down.ps1 (LabGuard is not loaded)' }

$exerciseId = 'a16-e05-backup-and-restore-vm'
$rgName = Get-LabResourceGroupName -Prefix $LabEnv.prefix -ExerciseId $exerciseId

Write-Warning @"
A16 e05 teardown order (do this before the group delete, or the vault delete may fail):
1. Stop backup and delete backup data for every protected item (az backup protection disable --delete-backup-data). Items stay soft-deleted.
2. Soft-deleted backup items are kept 14 days by default (configurable 14–180 days). A vault with items, including soft-deleted items, may need those items handled or purged before the vault can be deleted; check the delete result and the Learn page. In Azure public regions you cannot disable soft delete from the portal or current clients. Source: https://learn.microsoft.com/azure/backup/backup-azure-enhanced-soft-delete-about
3. Delete restored VMs/disks you created. Then request group delete.
4. Confirm leftovers with: pwsh -File ../../../scripts/lab/lab-sweep.ps1
See also https://learn.microsoft.com/azure/backup/backup-azure-delete-vault
"@

$groups = @(Get-CourseResourceGroups -Prefix $LabEnv.prefix -ExerciseId $exerciseId)
if (-not $groups.Count) {
    Write-Host "down.ps1: no course-tagged resource group named '$rgName'."
    return
}
foreach ($g in $groups) {
    $r = Remove-LabResourceGroup -Group $g -Prefix $LabEnv.prefix -WhatIf:$WhatIfPreference
    if ($r.Skipped) { continue }
    Write-Host "down.ps1: $(if ($WhatIfPreference) { 'would delete' } else { 'deleting' }) $($r.Name) ($($r.Resources) resource(s))$(if ($r.Warnings.Count) { "; $($r.Warnings.Count) soft-delete warning(s) above" }). Confirm with: group exists --name $($r.Name)."
}
