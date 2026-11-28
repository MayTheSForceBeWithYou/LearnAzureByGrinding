BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a07-e01-storage-ip-firewall' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'is StorageV2 Standard_LRS with HTTPS, TLS 1.2, no public blobs, no shared key, and course tags' {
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

    It 'denies by default, allows the allowedIps param, and bypasses AzureServices' {
        $st = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts')
        $st.Count | Should -Be 1
        $deny = Get-PropertyValue -Object $st[0].Resource -Path 'properties.networkAcls.defaultAction'
        $deny.Found | Should -BeTrue
        "$($deny.Value)" | Should -Match 'Deny'
        $bypass = Get-PropertyValue -Object $st[0].Resource -Path 'properties.networkAcls.bypass'
        $bypass.Found | Should -BeTrue
        "$($bypass.Value)" | Should -Match 'AzureServices'
        $raw = ConvertTo-Json $st[0].Resource -Depth 40 -Compress
        $raw | Should -Match 'ipRules'
        $raw | Should -Match "parameters\('allowedIps'\)|allowedIps"
    }
}
