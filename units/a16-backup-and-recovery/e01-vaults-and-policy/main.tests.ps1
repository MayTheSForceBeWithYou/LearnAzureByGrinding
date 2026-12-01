BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry

    function script:Get-TagsJson {
        param($Resource)
        ConvertTo-Json $Resource.tags -Depth 8 -Compress
    }
}

Describe 'a16-e01-vaults-and-policy' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'declares rsv-a16e01-* (RS0/Standard), dpv-a16e01-* (Backup vault LRS), and pol-a16e01-* (AzureIaasVM V1 Daily 02:00 UTC, 30 days)' {
        $rsv = @(Get-TemplateResources -Template $template -Type 'Microsoft.RecoveryServices/vaults')
        $rsv.Count | Should -Be 1
        "$($rsv[0].Name)" | Should -Match 'rsv-a16e01-'
        "$($rsv[0].Resource.sku.name)" | Should -Match '^(RS0|Standard)$'

        $dpv = @(Get-TemplateResources -Template $template -Type 'Microsoft.DataProtection/backupVaults')
        $dpv.Count | Should -Be 1
        "$($dpv[0].Name)" | Should -Match 'dpv-a16e01-'
        "$($dpv[0].Resource.identity.type)" | Should -Match 'SystemAssigned'
        $store = Get-PropertyValue -Object $dpv[0].Resource -Path 'properties.storageSettings[0].datastoreType'
        $store.Found | Should -BeTrue
        "$($store.Value)" | Should -Be 'VaultStore'
        $redundancy = Get-PropertyValue -Object $dpv[0].Resource -Path 'properties.storageSettings[0].type'
        $redundancy.Found | Should -BeTrue
        "$($redundancy.Value)" | Should -Be 'LocallyRedundant'

        $pol = @(Get-TemplateResources -Template $template -Type 'Microsoft.RecoveryServices/vaults/backupPolicies')
        $pol.Count | Should -Be 1
        "$($pol[0].Name)" | Should -Match 'pol-a16e01-'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.backupManagementType'; Value = 'AzureIaasVM' }
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.policyType'; Value = 'V1' }
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.schedulePolicy.scheduleRunFrequency'; Value = 'Daily' }
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.retentionPolicy.dailySchedule.retentionDuration.count'; Value = 30 }
            @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.instantRpRetentionRangeInDays'; Value = 2 }
        ) | Should -BeNullOrEmpty
        # ARM JSON deserializes ISO schedule times as DateTime; compare via ConvertTo-Json.
        $runAt = Get-PropertyValue -Object $pol[0].Resource -Path 'properties.schedulePolicy.scheduleRunTimes[0]'
        $keepAt = Get-PropertyValue -Object $pol[0].Resource -Path 'properties.retentionPolicy.dailySchedule.retentionTimes[0]'
        $runAt.Found | Should -BeTrue
        $keepAt.Found | Should -BeTrue
        (ConvertTo-Json $runAt.Value -Compress) | Should -Match '2025-01-01T02:00:00Z'
        (ConvertTo-Json $keepAt.Value -Compress) | Should -Match '2025-01-01T02:00:00Z'

        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $rsvTags = Get-TagsJson -Resource $rsv[0].Resource
        $dpvTags = Get-TagsJson -Resource $dpv[0].Resource
        $usesParam = ($rsvTags -match "parameters\('tags'\)") -and ($dpvTags -match "parameters\('tags'\)")
        $usesUnion = ($rsvTags -match 'union\(') -or ($dpvTags -match 'union\(')
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
