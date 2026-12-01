BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry

    function script:Get-IpSecurityRestrictions {
        $apps = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/sites')
        $fromSite = @()
        foreach ($app in $apps) {
            $fromSite += @($app.Resource.properties.siteConfig.ipSecurityRestrictions)
        }
        $fromConfig = @()
        foreach ($cfg in @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/sites/config')) {
            $fromConfig += @($cfg.Resource.properties.ipSecurityRestrictions)
        }
        @($fromSite + $fromConfig | Where-Object { $null -ne $_ })
    }
}

Describe 'a14-e02-scale-and-network-settings' {
    It 'still declares the plan and the app' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'has the change listed in ExpectProperties' {
        Test-ExpectProperties -Template $template -Expect $manifest.ExpectProperties | Should -BeNullOrEmpty
    }

    It 'keeps HTTPS, TLS 1.2, and FtpsOnly, and adds allow-office for 203.0.113.0/24 at priority 100' {
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.httpsOnly'; Value = $true }
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.siteConfig.minTlsVersion'; Value = '1.2' }
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.siteConfig.ftpsState'; Value = 'FtpsOnly' }
        ) | Should -BeNullOrEmpty
        $plans = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/serverfarms')
        $plans.Count | Should -Be 1
        "$($plans[0].Name)" | Should -Match 'asp-a14e02-'
        $apps = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/sites')
        $apps.Count | Should -Be 1
        "$($apps[0].Name)" | Should -Match 'app-a14e02-'
        $rules = @(Get-IpSecurityRestrictions)
        $office = @($rules | Where-Object {
                "$($_.name)" -eq 'allow-office' -or "$($_.Name)" -eq 'allow-office'
            })
        $office.Count | Should -BeGreaterThan 0
        $ip = "$($office[0].ipAddress)"
        if (-not $ip) { $ip = "$($office[0].IpAddress)" }
        $ip | Should -Be '203.0.113.0/24'
        $action = "$($office[0].action)"
        if (-not $action) { $action = "$($office[0].Action)" }
        $action | Should -Be 'Allow'
        $priority = $office[0].priority
        if ($null -eq $priority) { $priority = $office[0].Priority }
        "$priority" | Should -Be '100'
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
