BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $script:Guard = $null
    function global:Assert-LabContext {
        [CmdletBinding()]
        param(
            [Parameter(Mandatory)][ValidateSet('Resource', 'Entra')][string]$Scope,
            $LabEnv
        )
        $script:Guard = [pscustomobject]@{
            Scope   = $Scope
            AzCount = @(Get-AzMockCalls).Count
            LabEnv  = $LabEnv
        }
    }
    Enable-AzMock -Fixtures @{
        'network lb show'       = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'fixtures/lb-show.json')
        'network lb probe list' = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'fixtures/probes.json')
        'network lb rule list'  = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'fixtures/rules.json')
    }
    . (Join-Path $PSScriptRoot 'main.ps1')
    $script:LabEnv = [pscustomobject]@{
        expectedTenantId       = '00000000-0000-0000-0000-000000000000'
        expectedSubscriptionId = '00000000-0000-0000-0000-000000000000'
    }
    $script:CallArgs = @{
        LabEnv        = $script:LabEnv
        ResourceGroup = 'lagb-a11-e06'
        LbName        = 'lbe-a11e06-app'
    }
}
AfterAll { Disable-AzMock }

Describe 'a11-e06-troubleshoot-public-load-balancer' {
    It 'calls Assert-LabContext -Scope Resource before any az command' {
        $script:Guard = $null
        Invoke-TroubleshootPublicLoadBalancer @script:CallArgs
        $script:Guard | Should -Not -BeNullOrEmpty
        $script:Guard.Scope | Should -Be 'Resource'
        $script:Guard.AzCount | Should -Be 0
        @(Get-AzMockCalls).Count | Should -BeGreaterThan 0
    }

    It 'shows the load balancer and lists its probes and rules' {
        Invoke-TroubleshootPublicLoadBalancer @script:CallArgs
        $calls = @(Get-AzMockCalls)
        $show = @($calls | Where-Object { $_ -match '^network lb show\b' })
        $probes = @($calls | Where-Object { $_ -match '^network lb probe list\b' })
        $rules = @($calls | Where-Object { $_ -match '^network lb rule list\b' })
        $show.Count | Should -BeGreaterThan 0
        $probes.Count | Should -BeGreaterThan 0
        $rules.Count | Should -BeGreaterThan 0
    }
}
