#Requires -Version 7.4
<#
.SYNOPSIS
  Resource-group-scope up.ps1 for the A14 e06 B1 custom-domain optional lab.
.DESCRIPTION
  Contract (docs/AUTHORING-INFRA.md):
  - lab-up.ps1 calls: & up.ps1 -Context <ctx> -Tags <tags> -LabEnv <env> -WhatIf:<bool>
    ONLY after Read-LabEnv, Assert-LabContext, and the budget gate have passed.
  - Extra switches: -DeployCustomDomain -CustomHostName az104-lab.skopekreep.com.
    DNS CNAME and asuid TXT are created by the student at their own DNS host first.
    That switch then runs two deployments: hostname binding without TLS, then the
    managed certificate and SNI binding. This script never talks to a registrar and
    never logs a hostname as a secret.
  - Every CLI call goes through LabGuard functions (Invoke-LabAz and wrappers). Never sign in
    and never select a subscription from this script. Honour -WhatIf. Throw on failure.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]$Context,
    [Parameter(Mandatory)]$Tags,
    [Parameter(Mandatory)]$LabEnv,
    [switch]$DeployCustomDomain,
    [string]$CustomHostName
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Module LabGuard)) { throw 'up.ps1 runs only from scripts/lab/lab-up.ps1 (LabGuard is not loaded)' }

$rgName = Get-LabResourceGroupName -Prefix $LabEnv.prefix -ExerciseId 'a14-e06-custom-domain-and-managed-cert'
$null = New-LabResourceGroup -Name $rgName -Location $LabEnv.location -Tags $Tags -WhatIf:$WhatIfPreference

$paramFile = Join-Path $PSScriptRoot 'up.bicepparam'
$tagsFile = Join-Path ([IO.Path]::GetTempPath()) ('lagb-a14-e06-tags-' + [guid]::NewGuid().ToString('n') + '.json')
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
    if ($DeployCustomDomain) {
        if ([string]::IsNullOrWhiteSpace($CustomHostName)) {
            throw 'up.ps1 -DeployCustomDomain requires -CustomHostName (for example az104-lab.skopekreep.com). Create the CNAME and asuid TXT at your DNS host first.'
        }
        Write-Host "up.ps1: mapping hostname $CustomHostName (no TLS yet; DNS CNAME and asuid TXT must already exist)"
        $paramOverrides.Add('deployCustomDomain=true')
        $paramOverrides.Add("customHostName=$CustomHostName")
    }
    $null = Start-LabDeployment -ResourceGroup $rgName -Name 'lagb-a14-e06-app' `
        -TemplateFile (Join-Path $PSScriptRoot 'up.bicep') `
        -ParameterFile $paramFile `
        -Parameters @($paramOverrides) `
        -WhatIf:$WhatIfPreference
    if ($DeployCustomDomain) {
        Write-Host "up.ps1: hostname mapped; deploying managed certificate and SNI binding for $CustomHostName"
        $paramOverrides.Add('deployManagedCertificate=true')
        $null = Start-LabDeployment -ResourceGroup $rgName -Name 'lagb-a14-e06-cert' `
            -TemplateFile (Join-Path $PSScriptRoot 'up.bicep') `
            -ParameterFile $paramFile `
            -Parameters @($paramOverrides) `
            -WhatIf:$WhatIfPreference
    }
} finally {
    Remove-Item -LiteralPath $tagsFile -Force -ErrorAction SilentlyContinue -WhatIf:$false
}
Write-Host "up.ps1: group '$rgName' $(if ($WhatIfPreference) { 'would deploy' } else { 'deployed' }) a14-e06-custom-domain-and-managed-cert. An empty B1 plan still bills; tear down the same day."
$null = $Context
