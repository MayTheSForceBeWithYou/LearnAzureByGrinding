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
        'network nic show-effective-route-table' = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'fixtures/effective-route-table.json')
        'network watcher show-next-hop'          = '{"nextHopType":"VnetLocal","nextHopIpAddress":""}'
    }
    . (Join-Path $PSScriptRoot 'main.ps1')
    $script:LabEnv = [pscustomobject]@{
        expectedTenantId       = '00000000-0000-0000-0000-000000000000'
        expectedSubscriptionId = '00000000-0000-0000-0000-000000000000'
    }
    $script:CallArgs = @{
        LabEnv        = $script:LabEnv
        ResourceGroup = 'lagb-a09-e06'
        NicName       = 'nic-app'
        VmName        = 'vm-app'
        SourceIp      = '10.1.0.4'
        DestIp        = '10.1.0.20'
    }
}
AfterAll { Disable-AzMock }

Describe 'a09-e06-troubleshoot-connectivity' {
    It 'calls Assert-LabContext -Scope Resource before any az command' {
        $script:Guard = $null
        Invoke-TroubleshootConnectivity @script:CallArgs
        $script:Guard | Should -Not -BeNullOrEmpty
        $script:Guard.Scope | Should -Be 'Resource'
        $script:Guard.AzCount | Should -Be 0
        @(Get-AzMockCalls).Count | Should -BeGreaterThan 0
    }

    It 'reads the effective route table and asks Network Watcher for next hop' {
        Invoke-TroubleshootConnectivity @script:CallArgs
        $calls = @(Get-AzMockCalls)
        $routes = @($calls | Where-Object { $_ -match '^network nic show-effective-route-table\b' })
        $hop = @($calls | Where-Object { $_ -match '^network watcher show-next-hop\b' })
        $routes.Count | Should -BeGreaterThan 0
        $hop.Count | Should -BeGreaterThan 0
    }
}
