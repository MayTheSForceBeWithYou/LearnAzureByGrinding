BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a08-e01-file-share-soft-delete' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'keeps the storage account on HTTPS, TLS 1.2, and no shared key' {
        $st = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts')
        $st.Count | Should -Be 1
        "$($st[0].Name)" | Should -Match 'lagb'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'kind'; Value = 'StorageV2' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'sku.name'; Value = 'Standard_LRS' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.supportsHttpsTrafficOnly'; Value = $true }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.minimumTlsVersion'; Value = 'TLS1_2' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowBlobPublicAccess'; Value = $false }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowSharedKeyAccess'; Value = $false }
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
        $tagsJson = $st[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $tagsJson | Should -Match "parameters\('tags'\)"

    }

    It 'enables file-share soft delete on fileServices/default' {
        $fs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts/fileServices')
        $fs.Count | Should -Be 1
        "$($fs[0].Name)" | Should -Match 'default'
        $en = Get-PropertyValue -Object $fs[0].Resource -Path 'properties.shareDeleteRetentionPolicy.enabled'
        $en.Found | Should -BeTrue
        $en.Value | Should -BeTrue
        $days = Get-PropertyValue -Object $fs[0].Resource -Path 'properties.shareDeleteRetentionPolicy.days'
        $days.Found | Should -BeTrue
    }

    It 'declares a file share with a quota and an access tier' {
        $sh = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts/fileServices/shares')
        $sh.Count | Should -BeGreaterThan 0
        $quota = Get-PropertyValue -Object $sh[0].Resource -Path 'properties.shareQuota'
        $quota.Found | Should -BeTrue
        $tier = Get-PropertyValue -Object $sh[0].Resource -Path 'properties.accessTier'
        $tier.Found | Should -BeTrue
        "$($tier.Value)" | Should -Match 'TransactionOptimized|Hot|Cool|Premium'
    }
}
