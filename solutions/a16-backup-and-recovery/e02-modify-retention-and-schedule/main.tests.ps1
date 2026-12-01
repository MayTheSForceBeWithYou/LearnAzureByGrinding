BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a16-e02-modify-retention-and-schedule' {
    It 'still declares the vault and the backup policy' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'has the change listed in ExpectProperties' {
        Test-ExpectProperties -Template $template -Expect $manifest.ExpectProperties | Should -BeNullOrEmpty
    }

    It 'sets schedule and retention times to 2025-01-01T02:00:00Z' {
        $pol = @(Get-TemplateResources -Template $template -Type 'Microsoft.RecoveryServices/vaults/backupPolicies')
        $pol.Count | Should -Be 1
        # ARM JSON deserializes ISO schedule times as DateTime; compare via ConvertTo-Json.
        $runAt = Get-PropertyValue -Object $pol[0].Resource -Path 'properties.schedulePolicy.scheduleRunTimes[0]'
        $keepAt = Get-PropertyValue -Object $pol[0].Resource -Path 'properties.retentionPolicy.dailySchedule.retentionTimes[0]'
        $runAt.Found | Should -BeTrue
        $keepAt.Found | Should -BeTrue
        (ConvertTo-Json $runAt.Value -Compress) | Should -Match '2025-01-01T02:00:00Z'
        (ConvertTo-Json $keepAt.Value -Compress) | Should -Match '2025-01-01T02:00:00Z'
    }

    It 'keeps AzureIaasVM V1 Daily UTC with matching schedule and retention times, instant 2' {
        $rsv = @(Get-TemplateResources -Template $template -Type 'Microsoft.RecoveryServices/vaults')
        $rsv.Count | Should -Be 1
        "$($rsv[0].Name)" | Should -Match 'rsv-a16e02-'
        $pol = @(Get-TemplateResources -Template $template -Type 'Microsoft.RecoveryServices/vaults/backupPolicies')
        $pol.Count | Should -Be 1
        "$($pol[0].Name)" | Should -Match 'pol-a16e02-'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.backupManagementType'; Value = 'AzureIaasVM' }
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.policyType'; Value = 'V1' }
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.schedulePolicy.scheduleRunFrequency'; Value = 'Daily' }
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.timeZone'; Value = 'UTC' }
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.instantRpRetentionRangeInDays'; Value = 2 }
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.retentionPolicy.dailySchedule.retentionDuration.durationType'; Value = 'Days' }
        ) | Should -BeNullOrEmpty
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = ConvertTo-Json $rsv[0].Resource.tags -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
