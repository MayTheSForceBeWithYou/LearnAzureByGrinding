# Offline mocked-az tests for A14 e06 up.ps1 -DeployCustomDomain / -CustomHostName.
# Invoke-LabAz is mocked; a throwing global `az` is installed first so CI never reaches the real CLI.
BeforeAll {
    function global:az { throw 'TEST BUG: the real az was called' }
    $labDir = Split-Path $PSScriptRoot -Parent
    Import-Module (Join-Path $labDir 'LabGuard.psm1') -Force
    $script:ExDir = (Resolve-Path (Join-Path $labDir '../../units/a14-app-service/e06-custom-domain-and-managed-cert')).Path
    $script:Up = Join-Path $script:ExDir 'up.ps1'
    $script:LabEnv = [pscustomobject]@{ prefix = 'lagb'; location = 'eastus'; owner = 'n8' }
    $script:Tags = [ordered]@{
        course   = 'LearnAzureByGrinding'
        unit     = 'a14-app-service'
        exercise = 'a14-e06-custom-domain-and-managed-cert'
        owner    = 'n8'
        expires  = '2026-12-31T00:00:00Z'
    }
    $script:Context = [pscustomobject]@{ TenantId = '00000000-0000-0000-0000-000000000000' }
    $script:LiveHost = 'az104-lab.skopekreep.com'
    function script:Get-DeployArgs {
        foreach ($row in $script:CallArgs) {
            if ($row.Count -ge 1 -and $row[0] -eq 'deployment') { return @($row) }
        }
        @()
    }
}

AfterAll {
    Remove-Item -Path function:global:az -ErrorAction SilentlyContinue
}

Describe 'a14-e06 up.ps1 DeployCustomDomain overrides' {
    BeforeEach {
        $script:CallArgs = [System.Collections.Generic.List[object]]::new()
        $capture = $script:CallArgs
        Mock -ModuleName LabGuard Invoke-LabAz {
            $capture.Add(@($Arguments))
            if ($Arguments.Count -ge 1 -and $Arguments[0] -eq 'group') {
                return [pscustomobject]@{ name = 'created' }
            }
            return [pscustomobject]@{ properties = @{ provisioningState = 'Succeeded' } }
        }
    }

    It 'passes deployCustomDomain=true and customHostName after the bicepparam when -DeployCustomDomain is set' {
        $out = & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv `
            -DeployCustomDomain -CustomHostName $script:LiveHost *>&1 | Out-String
        $deploy = Get-DeployArgs
        $deploy.Count | Should -BeGreaterThan 0
        $joined = $deploy -join ' '
        $paramFile = Join-Path $script:ExDir 'up.bicepparam'
        $firstParams = [array]::IndexOf($deploy, '--parameters')
        $firstParams | Should -BeGreaterThan -1
        $deploy[$firstParams + 1] | Should -Be $paramFile
        $joined | Should -Match 'deployCustomDomain=true'
        $joined | Should -Match ([regex]::Escape("customHostName=$($script:LiveHost)"))
        $out | Should -Match ([regex]::Escape($script:LiveHost))
        $out | Should -Not -Match '(?i)password|secret|sas'
    }

    It 'does not pass deployCustomDomain or customHostName overrides without the switch' {
        & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv *> $null
        $joined = (Get-DeployArgs) -join ' '
        $joined | Should -Match 'deployment group create'
        $joined | Should -Not -Match 'deployCustomDomain='
        $joined | Should -Not -Match 'customHostName='
    }

    It 'throws when -DeployCustomDomain is set without -CustomHostName' {
        { & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv -DeployCustomDomain } |
            Should -Throw '*CustomHostName*'
        @(Get-DeployArgs).Count | Should -Be 0
    }
}
