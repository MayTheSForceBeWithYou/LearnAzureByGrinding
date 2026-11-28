BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a10-e06-private-endpoint-blob' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'disables public storage access, uses groupIds blob, and wires privatelink.blob DNS' {
        $st = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts')
        $st.Count | Should -Be 1
        "$($st[0].Name)" | Should -Match 'lagb'
        "$($st[0].Name)" | Should -Not -Match '-'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'kind'; Value = 'StorageV2' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.supportsHttpsTrafficOnly'; Value = $true }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.minimumTlsVersion'; Value = 'TLS1_2' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowBlobPublicAccess'; Value = $false }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowSharedKeyAccess'; Value = $false }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.publicNetworkAccess'; Value = 'Disabled' }
        ) | Should -BeNullOrEmpty
        $pe = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/privateEndpoints')
        $pe.Count | Should -Be 1
        $conns = @($pe[0].Resource.properties.privateLinkServiceConnections)
        $conns.Count | Should -BeGreaterThan 0
        $gids = @($conns[0].properties.groupIds)
        $gids | Should -Contain 'blob'
        $zones = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/privateDnsZones')
        $zones.Count | Should -Be 1
        "$($zones[0].Name)" | Should -Match 'privatelink\.blob\.core\.windows\.net'
        "$($zones[0].Resource.location)" | Should -Be 'global'
        @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/privateDnsZones/virtualNetworkLinks').Count | Should -BeGreaterThan 0
        @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups').Count | Should -BeGreaterThan 0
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
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
