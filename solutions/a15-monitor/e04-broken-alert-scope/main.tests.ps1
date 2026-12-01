BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a15-e04-broken-alert-scope' {
    It 'still declares workspace lagb-a15e04-logs, storage lagba15e04*, and metric alert alert-a15e04-tx' {
        $workspaces = @(Get-TemplateResources -Template $template -Type 'Microsoft.OperationalInsights/workspaces')
        $workspaces.Count | Should -Be 1
        "$($workspaces[0].Name)" | Should -Match 'lagb-a15e04-logs'
        $accounts = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts')
        $accounts.Count | Should -Be 1
        "$($accounts[0].Name)" | Should -Match 'lagba15e04'
        $alerts = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/metricAlerts')
        $alerts.Count | Should -Be 1
        "$($alerts[0].Name)" | Should -Match 'alert-a15e04-tx'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Insights/metricAlerts'; Path = 'properties.evaluationFrequency'; Value = 'PT5M' }
            @{ ResourceType = 'Microsoft.Insights/metricAlerts'; Path = 'properties.windowSize'; Value = 'PT15M' }
        ) | Should -BeNullOrEmpty
    }

    It 'scopes the Transactions metric alert to the storage account, not the workspace' {
        $alerts = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/metricAlerts')
        $scopes = @($alerts[0].Resource.properties.scopes | ForEach-Object { "$_" })
        $scopes.Count | Should -BeGreaterThan 0
        ($scopes -join ' ') | Should -Match 'storageAccounts'
        ($scopes -join ' ') | Should -Not -Match 'workspaces'
        $allOf = @($alerts[0].Resource.properties.criteria.allOf)
        "$($allOf[0].metricName)" | Should -Be 'Transactions'
        "$($allOf[0].metricNamespace)" | Should -Match 'storageAccounts'
    }
}
