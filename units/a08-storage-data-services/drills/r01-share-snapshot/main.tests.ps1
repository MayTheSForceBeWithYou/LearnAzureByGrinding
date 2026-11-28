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
        'storage share-rm snapshot' = '{"name":"labshare","snapshotTime":"2026-11-28T00:00:00.0000000Z"}'
        'storage share-rm list'     = '[]'
    }
    . (Join-Path $PSScriptRoot 'main.ps1')
    $script:LabEnv = [pscustomobject]@{
        expectedTenantId       = '00000000-0000-0000-0000-0000000000aa'
        expectedSubscriptionId = '00000000-0000-0000-0000-0000000000bb'
    }
    $script:CallArgs = @{
        LabEnv        = $script:LabEnv
        AccountName   = 'lagbaccount'
        ResourceGroup = 'lagb-a08-r01-share-snapshot'
        ShareName     = 'labshare'
    }
}
AfterAll { Disable-AzMock }

Describe 'a08-r01-share-snapshot' {
    It 'calls Assert-LabContext -Scope Resource before any az command' {
        $script:Guard = $null
        Invoke-FileShareSnapshot @script:CallArgs
        $script:Guard | Should -Not -BeNullOrEmpty
        $script:Guard.Scope | Should -Be 'Resource'
        $script:Guard.AzCount | Should -Be 0
        @(Get-AzMockCalls).Count | Should -BeGreaterThan 0
    }

    It 'snapshots the share with share-rm, then lists snapshots' {
        Invoke-FileShareSnapshot @script:CallArgs
        $calls = @(Get-AzMockCalls)
        $snap = @($calls | Where-Object { $_ -match '^storage share-rm snapshot\b' })
        $list = @($calls | Where-Object { $_ -match '^storage share-rm list\b' -and $_ -match '--include-snapshot' })
        $snap.Count | Should -BeGreaterThan 0
        $list.Count | Should -BeGreaterThan 0
        $idxSnap = [array]::IndexOf($calls, $snap[0])
        $idxList = [array]::IndexOf($calls, $list[0])
        $idxSnap | Should -BeLessThan $idxList
    }
}
