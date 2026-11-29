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
        'storage container policy create' = '{}'
        'storage container generate-sas'  = 'sv=2023-11-03&si=read1&sr=c&sig=NOTAREALSIGNATURE'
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
        PolicyName    = 'read1'
        AccountKey    = 'ZmFrZUtleQ=='
        Permissions   = 'r'
        Expiry        = '2026-12-31T00:00:00Z'
    }
}
AfterAll { Disable-AzMock }

Describe 'a07-e03-stored-access-policy' {
    It 'calls Assert-LabContext -Scope Resource before any az command' {
        $script:Guard = $null
        Invoke-StoredAccessPolicySas @script:CallArgs
        $script:Guard | Should -Not -BeNullOrEmpty
        $script:Guard.Scope | Should -Be 'Resource'
        $script:Guard.AzCount | Should -Be 0
        @(Get-AzMockCalls).Count | Should -BeGreaterThan 0
    }

    It 'creates a stored access policy, then generates a SAS bound to that policy name' {
        Invoke-StoredAccessPolicySas @script:CallArgs
        $calls = @(Get-AzMockCalls)
        $create = @($calls | Where-Object { $_ -match '^storage container policy create\b' })
        $sas = @($calls | Where-Object { $_ -match '^storage container generate-sas\b' -and $_ -match '--policy-name' })
        $create.Count | Should -BeGreaterThan 0
        $sas.Count | Should -BeGreaterThan 0
        $idxCreate = [array]::IndexOf($calls, $create[0])
        $idxSas = [array]::IndexOf($calls, $sas[0])
        $idxCreate | Should -BeLessThan $idxSas
        $sas[0] | Should -Match 'read1'
        $sas[0] | Should -Not -Match '--as-user'
    }
}
