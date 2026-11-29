#Requires -Version 7.4
<#
.SYNOPSIS
  Resource-group-scope up.ps1 for the C2 hub-spoke optional lab.
.DESCRIPTION
  Contract (docs/AUTHORING-INFRA.md):
  - lab-up.ps1 calls: & up.ps1 -Context <ctx> -Tags <tags> -LabEnv <env> -WhatIf:<bool>
    ONLY after Read-LabEnv, Assert-LabContext, and the budget gate have passed.
  - Every CLI call goes through LabGuard functions (Invoke-LabAz and wrappers). Never sign in
    and never select a subscription from this script. Honour -WhatIf. Throw on failure.
  - Deploys up.bicep with up.bicepparam (SPEC 10.7), then overlays lab-up's tags and location
    so expires/lab-sweep stay correct.
  - Optional Bastion Basic: -DeployBastion. Off by default. Developer is not available in East US.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]$Context,
    [Parameter(Mandatory)]$Tags,
    [Parameter(Mandatory)]$LabEnv,
    [switch]$DeployBastion
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Module LabGuard)) { throw 'up.ps1 runs only from scripts/lab/lab-up.ps1 (LabGuard is not loaded)' }

$rgName = Get-LabResourceGroupName -Prefix $LabEnv.prefix -ExerciseId 'c2-e01-hub-spoke-network'
$null = New-LabResourceGroup -Name $rgName -Location $LabEnv.location -Tags $Tags -WhatIf:$WhatIfPreference

$paramFile = Join-Path $PSScriptRoot 'up.bicepparam'
$tagsFile = Join-Path ([IO.Path]::GetTempPath()) ('lagb-c2-e01-tags-' + [guid]::NewGuid().ToString('n') + '.json')
try {
    @{
        contentVersion = '1.0.0.0'
        parameters     = @{
            tags = @{ value = $Tags }
        }
    } | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $tagsFile -Encoding utf8NoBOM -WhatIf:$false
    $paramOverrides = [System.Collections.Generic.List[string]]::new()
    $paramOverrides.Add("@$tagsFile")
    $paramOverrides.Add("location=$($LabEnv.location)")
    if ($DeployBastion) {
        $paramOverrides.Add('deployBastion=true')
    }
    $null = Start-LabDeployment -ResourceGroup $rgName -Name 'lagb-c2-e01-hubspoke' `
        -TemplateFile (Join-Path $PSScriptRoot 'up.bicep') `
        -ParameterFile $paramFile `
        -Parameters @($paramOverrides) `
        -WhatIf:$WhatIfPreference
} finally {
    Remove-Item -LiteralPath $tagsFile -Force -ErrorAction SilentlyContinue -WhatIf:$false
}
Write-Host "up.ps1: group '$rgName' $(if ($WhatIfPreference) { 'would deploy' } else { 'deployed' }) c2-e01-hub-spoke-network."
$null = $Context
