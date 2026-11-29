BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $script:Guard = $null
    $script:AzCopyCalls = [System.Collections.Generic.List[string]]::new()
    function global:Assert-LabContext {
        [CmdletBinding()]
        param(
            [Parameter(Mandatory)][ValidateSet('Resource', 'Entra')][string]$Scope,
            $LabEnv
        )
        $script:Guard = [pscustomobject]@{
            Scope      = $Scope
            AzCopyCount = @($script:AzCopyCalls).Count
            LabEnv     = $LabEnv
        }
    }
    function global:azcopy {
        $line = ($args | ForEach-Object { "$_" }) -join ' '
        $script:AzCopyCalls.Add($line)
        $global:LASTEXITCODE = 0
        'azcopy mock ok'
    }
    Enable-AzMock -Fixtures @{
        'account show' = '{"id":"/subscriptions/00000000-0000-0000-0000-0000000000bb"}'
    }
    . (Join-Path $PSScriptRoot 'main.ps1')
    $script:LabEnv = [pscustomobject]@{
        expectedTenantId       = '00000000-0000-0000-0000-0000000000aa'
        expectedSubscriptionId = '00000000-0000-0000-0000-0000000000bb'
    }
    $script:CallArgs = @{
        LabEnv      = $script:LabEnv
        Source      = 'https://lagbaccount.blob.core.windows.net/lab'
        Destination = 'https://lagbaccount.blob.core.windows.net/lab-copy'
    }
}
AfterAll {
    Disable-AzMock
    Remove-Item -Path function:global:azcopy -ErrorAction SilentlyContinue
}

Describe 'a08-e06-azcopy-and-storage-explorer' {
    It 'calls Assert-LabContext -Scope Resource before AzCopy' {
        $script:Guard = $null
        $script:AzCopyCalls.Clear()
        Invoke-AzCopyRecursiveCopy @script:CallArgs
        $script:Guard | Should -Not -BeNullOrEmpty
        $script:Guard.Scope | Should -Be 'Resource'
        $script:Guard.AzCopyCount | Should -Be 0
        @($script:AzCopyCalls).Count | Should -BeGreaterThan 0
    }

    It 'copies recursively with Entra auth and without a key or SAS' {
        $script:AzCopyCalls.Clear()
        $env:AZCOPY_AUTO_LOGIN_TYPE = $null
        Invoke-AzCopyRecursiveCopy @script:CallArgs
        $copy = @($script:AzCopyCalls | Where-Object { $_ -match '^copy\b' -and $_ -match '--recursive' })
        $copy.Count | Should -BeGreaterThan 0
        $copy[0] | Should -Not -Match 'sig='
        $copy[0] | Should -Not -Match 'account-key'
        $copy[0] | Should -Not -Match 'sastoken'
        "$env:AZCOPY_AUTO_LOGIN_TYPE" | Should -Be 'AZCLI'
    }
}
