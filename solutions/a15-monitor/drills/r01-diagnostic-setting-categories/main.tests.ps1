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

Describe 'a15-r01-diagnostic-setting-categories' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'sends StorageRead, StorageWrite, and StorageDelete plus Transaction metrics to the given workspace' {
        $diags = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/diagnosticSettings')
        $diags.Count | Should -Be 1
        $diagJson = ConvertTo-Json $diags[0].Resource -Depth 8 -Compress
        $diagJson | Should -Match "parameters\('diagnosticSettingName'\)"
        "$($diags[0].Resource.properties.logAnalyticsDestinationType)" | Should -Be 'Dedicated'
        $scope = "$($diags[0].Resource.scope)"
        $scope | Should -Match 'blobServices'
        "$($diags[0].Resource.properties.workspaceId)" | Should -Match 'workspaces'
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
    }
}
