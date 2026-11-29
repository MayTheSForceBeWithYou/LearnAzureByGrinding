BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a08-e05-soft-delete-disabled' {
    It 'still declares a storage account, blobServices, and fileServices' {
        @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts').Count | Should -Be 1
        @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts/blobServices').Count | Should -Be 1
        @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts/fileServices').Count | Should -Be 1
    }

    It 'enables blob soft delete' {
        $blob = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts/blobServices')
        $en = Get-PropertyValue -Object $blob[0].Resource -Path 'properties.deleteRetentionPolicy.enabled'
        $en.Found | Should -BeTrue
        $en.Value | Should -BeTrue
    }

    It 'enables container soft delete' {
        $blob = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts/blobServices')
        $en = Get-PropertyValue -Object $blob[0].Resource -Path 'properties.containerDeleteRetentionPolicy.enabled'
        $en.Found | Should -BeTrue
        $en.Value | Should -BeTrue
    }

    It 'enables file-share soft delete' {
        $fs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts/fileServices')
        $en = Get-PropertyValue -Object $fs[0].Resource -Path 'properties.shareDeleteRetentionPolicy.enabled'
        $en.Found | Should -BeTrue
        $en.Value | Should -BeTrue
    }

    It 'keeps HTTPS, TLS 1.2, no public blobs, and no shared key' {
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.supportsHttpsTrafficOnly'; Value = $true }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.minimumTlsVersion'; Value = 'TLS1_2' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowBlobPublicAccess'; Value = $false }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowSharedKeyAccess'; Value = $false }
        ) | Should -BeNullOrEmpty
    }
}
