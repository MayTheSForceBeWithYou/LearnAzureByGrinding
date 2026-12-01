BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a14-e06-custom-domain-and-managed-cert' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'declares B1 Linux asp-a14e06-*, app app-a14e06-*, SNI hostNameBinding, and a managed certificate' {
        $plans = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/serverfarms')
        $plans.Count | Should -Be 1
        "$($plans[0].Name)" | Should -Match 'asp-a14e06-'
        "$($plans[0].Resource.sku.name)" | Should -Be 'B1'
        "$($plans[0].Resource.kind)" | Should -Match 'linux'
        $apps = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/sites')
        $apps.Count | Should -Be 1
        "$($apps[0].Name)" | Should -Match 'app-a14e06-'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.httpsOnly'; Value = $true }
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.siteConfig.minTlsVersion'; Value = '1.2' }
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.siteConfig.ftpsState'; Value = 'FtpsOnly' }
        ) | Should -BeNullOrEmpty
        $param = $template.parameters.customHostName
        $param | Should -Not -BeNullOrEmpty
        $binds = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/sites/hostNameBindings')
        $binds.Count | Should -BeGreaterThan 0
        $bindJson = ConvertTo-Json $binds[0].Resource -Depth 8 -Compress
        $bindJson | Should -Match 'SniEnabled'
        $certs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/certificates')
        $certs.Count | Should -BeGreaterThan 0
        $certJson = ConvertTo-Json $certs[0].Resource.properties -Depth 8 -Compress
        $certJson | Should -Match 'canonicalName|serverFarmId'
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $plans[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
