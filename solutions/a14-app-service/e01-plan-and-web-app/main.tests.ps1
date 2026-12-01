BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a14-e01-plan-and-web-app' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'declares an F1 Linux plan asp-a14e01-* and app app-a14e01-* with HTTPS, TLS 1.2, and FtpsOnly' {
        $plans = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/serverfarms')
        $plans.Count | Should -Be 1
        "$($plans[0].Name)" | Should -Match 'asp-a14e01-'
        "$($plans[0].Resource.sku.name)" | Should -Be 'F1'
        "$($plans[0].Resource.kind)" | Should -Match 'linux'
        $reserved = $plans[0].Resource.properties.reserved
        if ($null -eq $reserved) { $reserved = $plans[0].Resource.properties.Reserved }
        "$reserved" | Should -Be 'True'
        $apps = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/sites')
        $apps.Count | Should -Be 1
        "$($apps[0].Name)" | Should -Match 'app-a14e01-'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.httpsOnly'; Value = $true }
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.siteConfig.minTlsVersion'; Value = '1.2' }
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.siteConfig.ftpsState'; Value = 'FtpsOnly' }
        ) | Should -BeNullOrEmpty
        $fx = "$($apps[0].Resource.properties.siteConfig.linuxFxVersion)"
        $fx | Should -Not -BeNullOrEmpty
        $farm = "$($apps[0].Resource.properties.serverFarmId)"
        $farm | Should -Match 'serverfarms'
        $bindings = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/sites/hostNameBindings')
        $bindings.Count | Should -Be 0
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
