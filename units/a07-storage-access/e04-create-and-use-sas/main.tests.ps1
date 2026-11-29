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
        'storage blob generate-sas' = 'sv=2023-11-03&sr=b&sp=r&se=2026-12-31T00:00:00Z&spr=https&sig=NOTAREALSIGNATURE'
        'storage blob download'     = '{}'
    }
    . (Join-Path $PSScriptRoot 'main.ps1')
    $script:LabEnv = [pscustomobject]@{
        expectedTenantId       = '00000000-0000-0000-0000-0000000000aa'
        expectedSubscriptionId = '00000000-0000-0000-0000-0000000000bb'
    }
    $script:CallArgs = @{
        LabEnv        = $script:LabEnv
        AccountName   = 'lagbaccount'
        ContainerName = 'lab'
        BlobName      = 'hello.txt'
        AccountKey    = 'ZmFrZUtleQ=='
        Expiry        = '2026-12-31T00:00:00Z'
    }
}
AfterAll { Disable-AzMock }

Describe 'a07-e04-create-and-use-sas' {
    It 'calls Assert-LabContext -Scope Resource before any az command' {
        $script:Guard = $null
        Invoke-CreateAndUseBlobSas @script:CallArgs
        $script:Guard | Should -Not -BeNullOrEmpty
        $script:Guard.Scope | Should -Be 'Resource'
        $script:Guard.AzCount | Should -Be 0
        @(Get-AzMockCalls).Count | Should -BeGreaterThan 0
    }

    It 'mints an account-key service SAS, then downloads with --sas-token' {
        Invoke-CreateAndUseBlobSas @script:CallArgs
        $calls = @(Get-AzMockCalls)
        $sas = @($calls | Where-Object { $_ -match '^storage blob generate-sas\b' })
        $dl = @($calls | Where-Object { $_ -match '^storage blob download\b' -and $_ -match '--sas-token' })
        $sas.Count | Should -BeGreaterThan 0
        $dl.Count | Should -BeGreaterThan 0
        $sas[0] | Should -Not -Match '--as-user'
        $idxSas = [array]::IndexOf($calls, $sas[0])
        $idxDl = [array]::IndexOf($calls, $dl[0])
        $idxSas | Should -BeLessThan $idxDl
    }
}
