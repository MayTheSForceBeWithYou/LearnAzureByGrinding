BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a15-e03-log-search-alert-rule' {
    It 'still declares the workspace and the scheduled query rule' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
        $workspaces = @(Get-TemplateResources -Template $template -Type 'Microsoft.OperationalInsights/workspaces')
        $workspaces.Count | Should -Be 1
        "$($workspaces[0].Name)" | Should -Match 'lagb-a15e03-logs'
        $rules = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/scheduledQueryRules')
        $rules.Count | Should -Be 1
        "$($rules[0].Name)" | Should -Match 'alert-a15e03-blob'
    }

    It 'has the change listed in ExpectProperties' {
        Test-ExpectProperties -Template $template -Expect $manifest.ExpectProperties | Should -BeNullOrEmpty
    }

    It 'queries StorageBlobLogs for StorageRead instead of AzureDiagnostics' {
        $rules = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/scheduledQueryRules')
        $allOf = @($rules[0].Resource.properties.criteria.allOf)
        $allOf.Count | Should -BeGreaterThan 0
        $query = "$($allOf[0].query)"
        $query | Should -Match 'StorageBlobLogs'
        $query | Should -Match 'StorageRead'
        $query | Should -Not -Match 'AzureDiagnostics'
        $scopes = @($rules[0].Resource.properties.scopes | ForEach-Object { "$_" })
        ($scopes -join ' ') | Should -Match 'workspaces'
        "$($rules[0].Resource.kind)" | Should -Be 'LogAlert'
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
