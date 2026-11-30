#Requires -Version 7.4
<#
.SYNOPSIS
  Guarded deploy for one [LAB] exercise into a dedicated, course-tagged resource group.
.DESCRIPTION
  1. Reads .lab-env.json (refuses if missing).
  2. Checks the Azure CLI context: personal tenant + subscription for resource labs, or the
     disposable Entra test tenant for unit A05 / directory changes. Refuses a corporate-looking
     tenant (anything containing 'deloitte', or a verified custom domain not allowed in .lab-env.json).
  3. Resource-scope labs in every unit except A02: refuses unless a subscription budget named
     budget.name (default lagb-monthly) with amount > 0 exists. -BudgetOverride deploys anyway
     with console warnings (no log file). This runs BEFORE the up.ps1 branch.
  4. If the exercise ships up.ps1, runs it (guards already passed) with -Context -Tags -LabEnv
     -WhatIf, plus any extra arguments that up.ps1 actually declares (Get-Command Parameters).
     Unknown extra names are refused (exit 2). SSH key file contents are never logged.
     See docs/AUTHORING-INFRA.md for the contract. Otherwise creates <prefix>-<exercise-id>
     with the SPEC 10.2 tags and deploys up.bicep (or the entry), with up.bicepparam when present.
  Use -WhatIf for a dry run: the read-only guard calls still run; nothing is created.
  Exit codes: 0 ok, 1 az failure, 2 usage, 3 refused by the guard (SPEC 7.7).
.EXAMPLE
  pwsh -File scripts/lab/lab-up.ps1 -Path units/a12-virtual-machines/e03-vm-lab -WhatIf
.EXAMPLE
  pwsh -File scripts/lab/lab-up.ps1 -Path units/a11-dns-and-load-balancing/e06-troubleshoot-public-load-balancer -DeployBackendVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Path,
    [int]$ExpiresInHours = 8,
    [switch]$BudgetOverride,
    [string]$EnvFile,
    [Parameter(ValueFromRemainingArguments)]
    [object[]]$RemainingArguments
)
$ErrorActionPreference = 'Stop'
if (-not (Get-Module LabGuard)) { Import-Module (Join-Path $PSScriptRoot 'LabGuard.psm1') }
$root = Get-LabRoot -Start $PSScriptRoot
if (-not (Get-Module AzGrinding)) { Import-Module (Join-Path $root 'lib/AzGrinding.psd1') }
if (-not $EnvFile) { $EnvFile = Join-Path $root '.lab-env.json' }

function Resolve-UpScriptParameter {
    param(
        [Parameter(Mandatory)][System.Collections.IDictionary]$Declared,
        [Parameter(Mandatory)][string[]]$Skip,
        [Parameter(Mandatory)][string]$Given
    )
    $exact = @($Declared.Keys | Where-Object { $_ -notin $Skip -and $_ -eq $Given })
    if ($exact.Count -eq 1) { return $exact[0] }
    foreach ($key in $Declared.Keys) {
        if ($key -in $Skip) { continue }
        foreach ($alias in @($Declared[$key].Aliases)) {
            if ($alias -eq $Given) { return $key }
        }
    }
    $prefixHits = [System.Collections.Generic.List[string]]::new()
    foreach ($key in $Declared.Keys) {
        if ($key -in $Skip) { continue }
        if ($key.StartsWith($Given, [System.StringComparison]::OrdinalIgnoreCase)) { $prefixHits.Add($key) }
        foreach ($alias in @($Declared[$key].Aliases)) {
            if ($alias.StartsWith($Given, [System.StringComparison]::OrdinalIgnoreCase) -and -not $prefixHits.Contains($key)) {
                $prefixHits.Add($key)
            }
        }
    }
    if ($prefixHits.Count -eq 1) { return $prefixHits[0] }
    if ($prefixHits.Count -gt 1) {
        throw "lab-up: -$Given is ambiguous among $($prefixHits -join ', ')."
    }
    $null
}

function ConvertTo-LabUpSwitchValue {
    param(
        [Parameter(Mandatory)]$Raw,
        [Parameter(Mandatory)][string]$Name
    )
    if ($Raw -is [bool]) { return $Raw }
    if ($Raw -is [byte] -or $Raw -is [int16] -or $Raw -is [int] -or $Raw -is [long]) { return [bool]$Raw }
    $bit = "$Raw".Trim().TrimStart('$')
    if ($bit -match '^(?i)true|1$') { return $true }
    if ($bit -match '^(?i)false|0$') { return $false }
    throw "lab-up: cannot convert '$Raw' to a switch value for -$Name."
}

function Test-LabUpLooksLikeParamName {
    param($Token, [System.Collections.IDictionary]$Declared, [string[]]$Skip)
    if ($null -eq $Token -or $Token -is [bool] -or $Token -is [byte] -or $Token -is [int16] -or $Token -is [int] -or $Token -is [long]) {
        return $false
    }
    $text = [string]$Token
    if ($text -notmatch '^-([A-Za-z_][\w]*)') { return $false }
    $given = $Matches[1]
    [bool](Resolve-UpScriptParameter -Declared $Declared -Skip $Skip -Given $given)
}

function ConvertTo-UpScriptPassthrough {
    param(
        [Parameter(Mandatory)][string]$UpScript,
        [AllowNull()][object[]]$Remaining
    )
    $splat = [ordered]@{}
    $list = @($Remaining | Where-Object { $null -ne $_ })
    if ($list.Count -eq 0) { return $splat }

    $command = Get-Command -Name $UpScript -CommandType ExternalScript -ErrorAction Stop
    $declared = $command.Parameters
    $common = [string[]](
        [System.Management.Automation.PSCmdlet]::CommonParameters +
        [System.Management.Automation.PSCmdlet]::OptionalCommonParameters
    )
    $skip = @('Context', 'Tags', 'LabEnv') + $common
    $leaf = Split-Path $UpScript -Leaf

    $i = 0
    while ($i -lt $list.Count) {
        $raw = [string]$list[$i]
        $nameToken = $null
        $inline = $null
        $hasInline = $false
        if ($raw -match '^-(?<n>[A-Za-z_][\w]*):(?<v>.*)$') {
            $nameToken = $Matches['n']
            $inline = $Matches['v']
            $hasInline = $true
        } elseif ($raw -match '^-(?<n>[A-Za-z_][\w]*)$') {
            $nameToken = $Matches['n']
        } else {
            throw "lab-up: unexpected extra argument (expected a -$leaf parameter)."
        }

        $resolved = Resolve-UpScriptParameter -Declared $declared -Skip $skip -Given $nameToken
        if (-not $resolved) {
            throw "lab-up: unknown argument -$nameToken (not a declared parameter of $leaf)."
        }
        $meta = $declared[$resolved]
        $isSwitch = [bool]$meta.SwitchParameter
        $takeValue = $false
        $value = $null

        if ($hasInline -and "$inline" -ne '') {
            $value = $inline
            $takeValue = $true
            $i++
        } elseif ($hasInline) {
            if ($i + 1 -ge $list.Count) { throw "lab-up: -$nameToken requires a value." }
            $value = $list[$i + 1]
            $takeValue = $true
            $i += 2
        } else {
            $hasNext = ($i + 1) -lt $list.Count
            $nextIsParam = $hasNext -and (Test-LabUpLooksLikeParamName -Token $list[$i + 1] -Declared $declared -Skip $skip)
            if ($isSwitch) {
                if ($hasNext -and -not $nextIsParam) {
                    $value = $list[$i + 1]
                    $takeValue = $true
                    $i += 2
                } else {
                    $value = $true
                    $takeValue = $true
                    $i++
                }
            } else {
                if (-not $hasNext -or $nextIsParam) { throw "lab-up: -$nameToken requires a value." }
                $value = $list[$i + 1]
                $takeValue = $true
                $i += 2
            }
        }
        if (-not $takeValue) { throw "lab-up: -$nameToken requires a value." }
        if ($isSwitch) {
            $splat[$resolved] = ConvertTo-LabUpSwitchValue -Raw $value -Name $nameToken
        } else {
            $splat[$resolved] = $value
        }
    }
    $splat
}

try {
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) { Write-Host "lab-up: no such exercise folder: $Path"; exit 2 }
    $dir = (Resolve-Path -LiteralPath $Path).Path
    $m = Get-ExerciseManifest -Path $dir
    if ('LAB' -notin $m.Tags) { Write-Host "lab-up: $Path is not tagged LAB; nothing to deploy"; exit 2 }
    $id = Get-ExerciseId -Path $dir
    $unit = Split-Path (Split-Path $dir -Parent) -Leaf
    $labEnv = Read-LabEnv -Path $EnvFile
    $scope = Get-LabScope -Unit $unit
    $upScript = Join-Path $dir 'up.ps1'
    $extra = [ordered]@{}
    if (Test-Path -LiteralPath $upScript) {
        $extra = ConvertTo-UpScriptPassthrough -UpScript $upScript -Remaining $RemainingArguments
    } elseif ($RemainingArguments -and @($RemainingArguments).Count -gt 0) {
        Write-Host 'lab-up: extra arguments are only forwarded when the exercise ships up.ps1.'
        exit 2
    }

    $ctx = Assert-LabContext -LabEnv $labEnv -Scope $scope
    Write-Host "lab-up: $scope scope OK (tenant $($ctx.TenantId)$(if ($scope -eq 'Resource') { ", subscription $($ctx.SubscriptionId)" }))"
    $tags = New-LabTags -Unit $unit -ExerciseId $id -Owner $labEnv.owner -ExpiresInHours $ExpiresInHours

    if ($scope -eq 'Resource' -and $unit -notmatch '^a02(-|$)') {
        if (-not (Test-LabBudget -LabEnv $labEnv)) {
            if (-not $BudgetOverride) { throw [System.Exception]::new('BUDGET') }
            Write-Warning '**************************************************************'
            Write-Warning "lab-up: NO A02 BUDGET '$($labEnv.budgetName)' FOUND. -BudgetOverride given; deploying anyway."
            Write-Warning '**************************************************************'
        }
    }

    if (Test-Path -LiteralPath $upScript) {
        $upSplat = @{
            Context = $ctx
            Tags    = $tags
            LabEnv  = $labEnv
            WhatIf  = $WhatIfPreference
        }
        foreach ($key in $extra.Keys) { $upSplat[$key] = $extra[$key] }
        & $upScript @upSplat
        Write-Host "lab-up: up.ps1 finished for $id$(if ($WhatIfPreference) { ' (dry run)' })"
        exit 0
    }
    if ($scope -eq 'Entra') { Write-Host "lab-up: Entra-scope labs ship an up.ps1; $Path has none"; exit 2 }

    $template = if (Test-Path -LiteralPath (Join-Path $dir 'up.bicep')) { Join-Path $dir 'up.bicep' } else { Join-Path $dir $m.Entry }
    $param = Join-Path $dir 'up.bicepparam'
    $rg = Get-LabResourceGroupName -Prefix $labEnv.prefix -ExerciseId $id
    $null = New-LabResourceGroup -Name $rg -Location $labEnv.location -Tags $tags -WhatIf:$WhatIfPreference
    $null = Start-LabDeployment -ResourceGroup $rg -TemplateFile $template -ParameterFile $(if (Test-Path -LiteralPath $param) { $param } else { $null }) -WhatIf:$WhatIfPreference
    Write-Host "lab-up: $(if ($WhatIfPreference) { 'dry run for' } else { 'deployed' }) $rg (expires $($tags.expires)). Tear down today: pwsh -File scripts/lab/lab-down.ps1 -Path $Path"
    exit 0
} catch {
    if ($_.Exception.GetType().Name -eq 'LabGuardRefusal') { Write-Host $_.Exception.Message -ForegroundColor Red; exit 3 }
    if ($_.Exception.Message -eq 'BUDGET') {
        Write-Host "lab guard refused: no subscription budget named '$($labEnv.budgetName)' with amount > 0 (az consumption budget list). Do the A02 budget lab first (SPEC 10.3), or pass -BudgetOverride to deploy anyway (console warning only)." -ForegroundColor Red
        exit 3
    }
    $msg = Get-LabAzShownText -Text ([string]$_.Exception.Message)
    if ($msg -like 'lab-up: unknown argument*' -or $msg -like 'lab-up: unexpected extra*' -or $msg -like 'lab-up: *requires a value*' -or $msg -like 'lab-up: *ambiguous*' -or $msg -like 'lab-up: cannot convert*') {
        Write-Host $msg -ForegroundColor Red
        exit 2
    }
    Write-Host "lab-up: $msg" -ForegroundColor Red
    exit 1
}
