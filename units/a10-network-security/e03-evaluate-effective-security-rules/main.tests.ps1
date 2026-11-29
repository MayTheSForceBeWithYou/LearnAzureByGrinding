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
        'network nic list-effective-nsg'  = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'fixtures/effective-nsg.json')
        'network watcher test-ip-flow'    = '{"access":"Allow","ruleName":"AllowVnetInBound"}'
    }
    . (Join-Path $PSScriptRoot 'main.ps1')
    $script:LabEnv = [pscustomobject]@{
        expectedTenantId       = '00000000-0000-0000-0000-000000000000'
        expectedSubscriptionId = '00000000-0000-0000-0000-000000000000'
    }
    $script:CallArgs = @{
        LabEnv        = $script:LabEnv
        ResourceGroup = 'lagb-a10-e03'
        NicName       = 'nic-web'
        VmName        = 'vm-web'
        Local         = '10.40.1.4:443'
        Remote        = '10.40.1.20:50000'
        Direction     = 'Inbound'
        Protocol      = 'TCP'
    }
}
AfterAll { Disable-AzMock }

Describe 'a10-e03-evaluate-effective-security-rules' {
    It 'calls Assert-LabContext -Scope Resource before any az command' {
        $script:Guard = $null
        Invoke-EvaluateEffectiveSecurityRules @script:CallArgs
        $script:Guard | Should -Not -BeNullOrEmpty
        $script:Guard.Scope | Should -Be 'Resource'
        $script:Guard.AzCount | Should -Be 0
        @(Get-AzMockCalls).Count | Should -BeGreaterThan 0
    }

    It 'lists effective NSGs and runs IP flow verify' {
        Invoke-EvaluateEffectiveSecurityRules @script:CallArgs
        $calls = @(Get-AzMockCalls)
        $nsg = @($calls | Where-Object { $_ -match '^network nic list-effective-nsg\b' })
        $flow = @($calls | Where-Object { $_ -match '^network watcher test-ip-flow\b' })
        $nsg.Count | Should -BeGreaterThan 0
        $flow.Count | Should -BeGreaterThan 0
    }
}
