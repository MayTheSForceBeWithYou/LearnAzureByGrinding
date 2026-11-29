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
        'storage account keys list'  = '[{"keyName":"key1","value":"fakePrimary==","permissions":"FULL"},{"keyName":"key2","value":"fakeSecondary==","permissions":"FULL"}]'
        'storage account keys renew' = '{}'
    }
    . (Join-Path $PSScriptRoot 'main.ps1')
    $script:LabEnv = [pscustomobject]@{
        expectedTenantId       = '00000000-0000-0000-0000-0000000000aa'
        expectedSubscriptionId = '00000000-0000-0000-0000-0000000000bb'
    }
    $script:CallArgs = @{
        LabEnv        = $script:LabEnv
        AccountName   = 'lagbaccount'
        ResourceGroup = 'lagb-a07-e06-rotate-and-list-keys'
    }
}
AfterAll { Disable-AzMock }

Describe 'a07-e06-rotate-and-list-keys' {
    It 'calls Assert-LabContext -Scope Resource before any az command' {
        $script:Guard = $null
        Invoke-RotateStorageAccountKeys @script:CallArgs
        $script:Guard | Should -Not -BeNullOrEmpty
        $script:Guard.Scope | Should -Be 'Resource'
        $script:Guard.AzCount | Should -Be 0
        @(Get-AzMockCalls).Count | Should -BeGreaterThan 0
    }

    It 'lists keys, regenerates the primary, then regenerates the secondary' {
        Invoke-RotateStorageAccountKeys @script:CallArgs
        $calls = @(Get-AzMockCalls)
        $list = @($calls | Where-Object { $_ -match '^storage account keys list\b' })
        $primary = @($calls | Where-Object { $_ -match '^storage account keys renew\b' -and $_ -match '--key primary' })
        $secondary = @($calls | Where-Object { $_ -match '^storage account keys renew\b' -and $_ -match '--key secondary' })
        $list.Count | Should -BeGreaterThan 0
        $primary.Count | Should -BeGreaterThan 0
        $secondary.Count | Should -BeGreaterThan 0
        $idxList = [array]::IndexOf($calls, $list[0])
        $idxPrimary = [array]::IndexOf($calls, $primary[0])
        $idxSecondary = [array]::IndexOf($calls, $secondary[0])
        $idxList | Should -BeLessThan $idxPrimary
        $idxPrimary | Should -BeLessThan $idxSecondary
    }
}
