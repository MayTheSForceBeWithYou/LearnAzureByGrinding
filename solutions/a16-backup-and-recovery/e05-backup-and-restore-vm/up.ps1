#Requires -Version 7.4
<#
.SYNOPSIS
  Resource-group-scope up.ps1 for the A16 e05 Backup optional lab.
.DESCRIPTION
  Contract (docs/AUTHORING-INFRA.md):
  - lab-up.ps1 calls: & up.ps1 -Context <ctx> -Tags <tags> -LabEnv <env> -WhatIf:<bool>
    ONLY after Read-LabEnv, Assert-LabContext, and the budget gate have passed.
  - Every CLI call goes through LabGuard functions (Invoke-LabAz and wrappers). Never sign in
    and never select a subscription from this script. Honour -WhatIf. Throw on failure.
  - Deploys up.bicep with up.bicepparam (SPEC 10.7), then overlays lab-up's tags and location
    so expires/lab-sweep stay correct.
  - Optional protected VM: -DeployProtectedVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub. The public
    key is passed as a --parameters override after the .bicepparam file. It is never written to
    disk and never echoed; at most the path is logged. Do not put a key in up.bicepparam.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]$Context,
    [Parameter(Mandatory)]$Tags,
    [Parameter(Mandatory)]$LabEnv,
    [switch]$DeployProtectedVm,
    [string]$SshPublicKeyPath
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Module LabGuard)) { throw 'up.ps1 runs only from scripts/lab/lab-up.ps1 (LabGuard is not loaded)' }

$rgName = Get-LabResourceGroupName -Prefix $LabEnv.prefix -ExerciseId 'a16-e05-backup-and-restore-vm'
$null = New-LabResourceGroup -Name $rgName -Location $LabEnv.location -Tags $Tags -WhatIf:$WhatIfPreference

$paramFile = Join-Path $PSScriptRoot 'up.bicepparam'
$tagsFile = Join-Path ([IO.Path]::GetTempPath()) ('lagb-a16-e05-tags-' + [guid]::NewGuid().ToString('n') + '.json')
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
    if ($DeployProtectedVm) {
        if ([string]::IsNullOrWhiteSpace($SshPublicKeyPath)) {
            throw 'up.ps1 -DeployProtectedVm requires -SshPublicKeyPath (a .pub file). Do not put a key in up.bicepparam.'
        }
        if (-not (Test-Path -LiteralPath $SshPublicKeyPath -PathType Leaf)) {
            throw "up.ps1: SSH public key file not found: $SshPublicKeyPath"
        }
        if (-not ($SshPublicKeyPath -like '*.pub')) {
            throw "up.ps1: -SshPublicKeyPath must end in .pub: $SshPublicKeyPath"
        }
        $sshPublicKey = (Get-Content -LiteralPath $SshPublicKeyPath -Raw).Trim()
        if (-not $sshPublicKey) {
            throw "up.ps1: SSH public key file is empty: $SshPublicKeyPath"
        }
        Write-Host "up.ps1: using SSH public key from $SshPublicKeyPath"
        $paramOverrides.Add('deployProtectedVm=true')
        $paramOverrides.Add("sshPublicKey=$sshPublicKey")
    }
    $null = Start-LabDeployment -ResourceGroup $rgName -Name 'lagb-a16-e05-backup' `
        -TemplateFile (Join-Path $PSScriptRoot 'up.bicep') `
        -ParameterFile $paramFile `
        -Parameters @($paramOverrides) `
        -WhatIf:$WhatIfPreference
} finally {
    Remove-Item -LiteralPath $tagsFile -Force -ErrorAction SilentlyContinue -WhatIf:$false
}
Write-Host "up.ps1: group '$rgName' $(if ($WhatIfPreference) { 'would deploy' } else { 'deployed' }) a16-e05-backup-and-restore-vm. Enabling backup starts a monthly protected-instance meter. Tear down the same day."
$null = $Context
