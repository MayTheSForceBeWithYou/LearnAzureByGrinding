BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a16-e03-broken-policy-schedule' {
    It 'still declares a Recovery Services vault and an AzureIaasVM V1 policy' {
        @(Get-TemplateResources -Template $template -Type 'Microsoft.RecoveryServices/vaults').Count | Should -Be 1
        $pol = @(Get-TemplateResources -Template $template -Type 'Microsoft.RecoveryServices/vaults/backupPolicies')
        $pol.Count | Should -Be 1
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.backupManagementType'; Value = 'AzureIaasVM' }
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.policyType'; Value = 'V1' }
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.schedulePolicy.scheduleRunFrequency'; Value = 'Daily' }
        ) | Should -BeNullOrEmpty
    }

    It 'sets Standard V1 instant restore snapshot retention to 1-5 days' {
        $pol = @(Get-TemplateResources -Template $template -Type 'Microsoft.RecoveryServices/vaults/backupPolicies')
        $got = Get-PropertyValue -Object $pol[0].Resource -Path 'properties.instantRpRetentionRangeInDays'
        $got.Found | Should -BeTrue
        [int]$got.Value | Should -BeGreaterOrEqual 1
        [int]$got.Value | Should -BeLessOrEqual 5
    }
}
