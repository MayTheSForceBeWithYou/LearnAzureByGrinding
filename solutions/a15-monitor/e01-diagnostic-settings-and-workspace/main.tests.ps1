BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry

    function script:Get-LogCategories {
        $diags = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/diagnosticSettings')
        $names = [System.Collections.Generic.List[string]]::new()
        foreach ($diag in $diags) {
            foreach ($entry in @($diag.Resource.properties.logs)) {
                if ($null -eq $entry) { continue }
                $enabled = $entry.enabled
                if ($null -eq $enabled) { $enabled = $entry.Enabled }
                if ("$enabled" -ne 'True') { continue }
                $cat = "$($entry.category)"
                if (-not $cat) { $cat = "$($entry.Category)" }
                if ($cat) { $names.Add($cat) }
            }
        }
        @($names)
    }
}

Describe 'a15-e01-diagnostic-settings-and-workspace' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'declares workspace lagb-a15e01-logs PerGB2018 30-day, storage lagba15e01*, and blob diagnostic setting Dedicated to that workspace' {
        $workspaces = @(Get-TemplateResources -Template $template -Type 'Microsoft.OperationalInsights/workspaces')
        $workspaces.Count | Should -Be 1
        "$($workspaces[0].Name)" | Should -Match 'lagb-a15e01-logs'
        "$($workspaces[0].Resource.properties.sku.name)" | Should -Be 'PerGB2018'
        "$($workspaces[0].Resource.properties.retentionInDays)" | Should -Be '30'

        $accounts = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts')
        $accounts.Count | Should -Be 1
        "$($accounts[0].Name)" | Should -Match 'lagba15e01'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'sku.name'; Value = 'Standard_LRS' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.supportsHttpsTrafficOnly'; Value = $true }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.minimumTlsVersion'; Value = 'TLS1_2' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowBlobPublicAccess'; Value = $false }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowSharedKeyAccess'; Value = $false }
        ) | Should -BeNullOrEmpty

        $diags = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/diagnosticSettings')
        $diags.Count | Should -Be 1
        "$($diags[0].Name)" | Should -Match 'diag-a15e01-blob'
        $scope = "$($diags[0].Resource.scope)"
        $scope | Should -Match 'blobServices'
        $dest = "$($diags[0].Resource.properties.logAnalyticsDestinationType)"
        $dest | Should -Be 'Dedicated'
        $workspaceId = "$($diags[0].Resource.properties.workspaceId)"
        $workspaceId | Should -Match 'workspaces'
        $cats = @(Get-LogCategories)
        $cats | Should -Contain 'StorageRead'
        $cats | Should -Contain 'StorageWrite'
        $cats | Should -Contain 'StorageDelete'
        $metrics = @($diags[0].Resource.properties.metrics)
        $tx = @($metrics | Where-Object {
                $c = "$($_.category)"; if (-not $c) { $c = "$($_.Category)" }
                $c -eq 'Transaction'
            })
        $tx.Count | Should -BeGreaterThan 0
        $txEnabled = $tx[0].enabled
        if ($null -eq $txEnabled) { $txEnabled = $tx[0].Enabled }
        "$txEnabled" | Should -Be 'True'

        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $workspaces[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
