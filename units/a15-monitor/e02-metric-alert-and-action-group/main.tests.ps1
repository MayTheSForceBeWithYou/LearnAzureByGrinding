BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a15-e02-metric-alert-and-action-group' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'declares storage lagba15e02*, action group ag-a15e02-email to a15-alerts@example.com, and Transactions metric alert alert-a15e02-tx' {
        $accounts = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts')
        $accounts.Count | Should -Be 1
        "$($accounts[0].Name)" | Should -Match 'lagba15e02'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'sku.name'; Value = 'Standard_LRS' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.supportsHttpsTrafficOnly'; Value = $true }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.minimumTlsVersion'; Value = 'TLS1_2' }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowBlobPublicAccess'; Value = $false }
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowSharedKeyAccess'; Value = $false }
        ) | Should -BeNullOrEmpty

        $groups = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/actionGroups')
        $groups.Count | Should -Be 1
        "$($groups[0].Name)" | Should -Match 'ag-a15e02-email'
        "$($groups[0].Resource.location)" | Should -Be 'global'
        "$($groups[0].Resource.properties.enabled)" | Should -Be 'True'
        $short = "$($groups[0].Resource.properties.groupShortName)"
        $short.Length | Should -BeLessOrEqual 12
        $receivers = @($groups[0].Resource.properties.emailReceivers)
        $receivers.Count | Should -BeGreaterThan 0
        $named = @($receivers | Where-Object { "$($_.name)" -eq 'ops-email' -or "$($_.Name)" -eq 'ops-email' })
        $pick = if ($named.Count) { $named[0] } else { $receivers[0] }
        $email = "$($pick.emailAddress)"
        if (-not $email) { $email = "$($pick.EmailAddress)" }
        $email | Should -Be 'a15-alerts@example.com'

        $alerts = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/metricAlerts')
        $alerts.Count | Should -Be 1
        "$($alerts[0].Name)" | Should -Match 'alert-a15e02-tx'
        "$($alerts[0].Resource.location)" | Should -Be 'global'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Insights/metricAlerts'; Path = 'properties.enabled'; Value = $true }
            @{ ResourceType = 'Microsoft.Insights/metricAlerts'; Path = 'properties.severity'; Value = 3 }
            @{ ResourceType = 'Microsoft.Insights/metricAlerts'; Path = 'properties.evaluationFrequency'; Value = 'PT5M' }
            @{ ResourceType = 'Microsoft.Insights/metricAlerts'; Path = 'properties.windowSize'; Value = 'PT15M' }
        ) | Should -BeNullOrEmpty
        $scopes = @($alerts[0].Resource.properties.scopes | ForEach-Object { "$_" })
        ($scopes -join ' ') | Should -Match 'storageAccounts'
        $criteria = $alerts[0].Resource.properties.criteria
        $allOf = @($criteria.allOf)
        $allOf.Count | Should -BeGreaterThan 0
        $metric = "$($allOf[0].metricName)"
        $metric | Should -Be 'Transactions'
        $agg = "$($allOf[0].timeAggregation)"
        $agg | Should -Be 'Total'
        $op = "$($allOf[0].operator)"
        $op | Should -Be 'GreaterThan'
        "$($allOf[0].threshold)" | Should -Be '10'
        $actions = @($alerts[0].Resource.properties.actions)
        $actions.Count | Should -BeGreaterThan 0
        $agId = "$($actions[0].actionGroupId)"
        $agId | Should -Match 'actionGroups'

        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $accounts[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
