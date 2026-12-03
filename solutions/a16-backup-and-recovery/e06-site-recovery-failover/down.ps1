#Requires -Version 7.4
<#
.SYNOPSIS
  Tear down the A16 e06 Site Recovery lab resource group after printing vault soft-delete warnings.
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

$exerciseId = 'a16-e06-site-recovery-failover'
$rgName = Get-LabResourceGroupName -Prefix $LabEnv.prefix -ExerciseId $exerciseId

Write-Warning @"
A16 e06 teardown order (do this before the group delete, or the vault delete may fail):
1. Cleanup test failover if one is running (deletes the test VMs; replication continues until you disable it).
2. Disable replication for every replicated item. Do not leave Azure-to-Azure replication running overnight: after 31 days the instance fee is `$25/month plus storage, egress, and any failover compute.
3. Delete failed-over or test VMs in the target region (westus2) if they exist.
4. Soft-deleted backup items (if you also enabled Backup on the vault) are kept 14 days by default (configurable 14–180 days). A vault with items, including soft-deleted items, may need those items handled or purged before the vault can be deleted; check the delete result and the Learn page. In Azure public regions you cannot disable soft delete. Source: https://learn.microsoft.com/azure/backup/backup-azure-enhanced-soft-delete-about
5. Then request group delete. Confirm leftovers with: pwsh -File ../../../scripts/lab/lab-sweep.ps1
See also https://learn.microsoft.com/azure/backup/backup-azure-delete-vault (disable replication for Azure Site Recovery replicated items before vault deletion).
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
