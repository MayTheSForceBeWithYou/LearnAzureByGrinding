#Requires -Version 7.4
<#
.SYNOPSIS
  Resource-group-scope up.ps1 for the A07 create-and-use-SAS lab.
.DESCRIPTION
  Contract (docs/AUTHORING-INFRA.md):
  - lab-up.ps1 calls: & up.ps1 -Context <ctx> -Tags <tags> -LabEnv <env> -WhatIf:<bool>
    ONLY after Read-LabEnv, Assert-LabContext, and the budget gate have passed.
  - Every az call goes through LabGuard functions (Invoke-LabAz and wrappers). Never az login,
    Connect-AzAccount, or az account set; never sign in. Honour -WhatIf. Throw on failure.
  - Deploys up.bicep with up.bicepparam (SPEC 10.7), then overlays lab-up's tags and location
    so expires/lab-sweep stay correct, plus the student public IPv4 for the storage firewall.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]$Context,
    [Parameter(Mandatory)]$Tags,
    [Parameter(Mandatory)]$LabEnv
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Module LabGuard)) { throw 'up.ps1 runs only from scripts/lab/lab-up.ps1 (LabGuard is not loaded)' }

function Get-LabClientIpv4 {
    if ($LabEnv.PSObject.Properties['clientIp'] -and "$($LabEnv.clientIp)".Trim()) {
        return "$($LabEnv.clientIp)".Trim()
    }
    if ($env:LAGB_CLIENT_IP -and $env:LAGB_CLIENT_IP.Trim()) {
        return $env:LAGB_CLIENT_IP.Trim()
    }
    try {
        $raw = Invoke-WebRequest -Uri 'https://api.ipify.org' -UseBasicParsing -TimeoutSec 15
        return "$($raw.Content)".Trim()
    } catch {
        throw "Could not look up your public IPv4 (api.ipify.org). Set LAGB_CLIENT_IP, or add clientIp to .lab-env.json. $_"
    }
}

$clientIp = Get-LabClientIpv4
if ($clientIp -notmatch '^((25[0-5]|2[0-4]\d|[01]?\d\d?)\.){3}(25[0-5]|2[0-4]\d|[01]?\d\d?)$') {
    throw "Client IP '$clientIp' is not an IPv4 address. Storage ipRules take IPv4. Set LAGB_CLIENT_IP."
}

$rgName = Get-LabResourceGroupName -Prefix $LabEnv.prefix -ExerciseId 'a07-e04-create-and-use-sas'
$null = New-LabResourceGroup -Name $rgName -Location $LabEnv.location -Tags $Tags -WhatIf:$WhatIfPreference

$paramFile = Join-Path $PSScriptRoot 'up.bicepparam'
$tagsFile = Join-Path ([IO.Path]::GetTempPath()) ('lagb-a07-e04-tags-' + [guid]::NewGuid().ToString('n') + '.json')
try {
    @{
        '$schema'      = 'https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#'
        contentVersion = '1.0.0.0'
        parameters     = @{
            tags = @{ value = $Tags }
        }
    } | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $tagsFile -Encoding utf8NoBOM -WhatIf:$false
    $null = Start-LabDeployment -ResourceGroup $rgName -Name 'lagb-a07-e04-sas' `
        -TemplateFile (Join-Path $PSScriptRoot 'up.bicep') `
        -ParameterFile $paramFile `
        -Parameters @("@$tagsFile", "location=$($LabEnv.location)", "allowedIp=$clientIp") `
        -WhatIf:$WhatIfPreference
} finally {
    Remove-Item -LiteralPath $tagsFile -Force -ErrorAction SilentlyContinue -WhatIf:$false
}
Write-Host "up.ps1: group '$rgName' $(if ($WhatIfPreference) { 'would deploy' } else { 'deployed' }) a07-e04-create-and-use-sas (firewall IP $clientIp)."
$null = $Context
