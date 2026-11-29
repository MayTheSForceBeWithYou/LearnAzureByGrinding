BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a08-e02-blob-lifecycle-rule' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'enables blob versioning on blobServices/default' {
        $blob = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts/blobServices')
        $blob.Count | Should -Be 1
        "$($blob[0].Name)" | Should -Match 'default'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Storage/storageAccounts/blobServices'; Path = 'properties.isVersioningEnabled'; Value = $true }
        ) | Should -BeNullOrEmpty
    }

    It 'declares a lifecycle policy: prefix filter, cool 30, archive 90, delete 365, version delete' {
        $pol = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts/managementPolicies')
        $pol.Count | Should -Be 1
        $raw = ConvertTo-Json $pol[0].Resource -Depth 50 -Compress
        $raw | Should -Match 'prefixMatch'
        $raw | Should -Match 'tierToCool'
        $raw | Should -Match 'tierToArchive'
        $raw | Should -Match 'daysAfterModificationGreaterThan'
        $raw | Should -Match 'daysAfterCreationGreaterThan'
        $raw | Should -Match "parameters\('prefixMatch'\)|prefixMatch"
        $raw | Should -Match "parameters\('versionDeleteDays'\)|versionDeleteDays"
        $cool = Get-PropertyValue -Object $pol[0].Resource -Path 'properties.policy.rules[0].definition.actions.baseBlob.tierToCool.daysAfterModificationGreaterThan'
        if (-not $cool.Found) {
            $raw | Should -Match '30'
        } else {
            [int]$cool.Value | Should -Be 30
        }
        $arch = Get-PropertyValue -Object $pol[0].Resource -Path 'properties.policy.rules[0].definition.actions.baseBlob.tierToArchive.daysAfterModificationGreaterThan'
        if ($arch.Found) { [int]$arch.Value | Should -Be 90 } else { $raw | Should -Match '90' }
        $del = Get-PropertyValue -Object $pol[0].Resource -Path 'properties.policy.rules[0].definition.actions.baseBlob.delete.daysAfterModificationGreaterThan'
        if ($del.Found) { [int]$del.Value | Should -Be 365 } else { $raw | Should -Match '365' }
        $raw | Should -Match '"version"'
    }

    It 'keeps shared-key access off' {
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowSharedKeyAccess'; Value = $false }
        ) | Should -BeNullOrEmpty
    }
}
