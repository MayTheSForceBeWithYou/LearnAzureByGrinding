BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a14-e04-broken-slot-plan-tier' {
    It 'still declares an app app-a14e04-* and a staging slot' {
        $apps = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/sites')
        $apps.Count | Should -Be 1
        "$($apps[0].Name)" | Should -Match 'app-a14e04-'
        $slots = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/sites/slots')
        $slots.Count | Should -BeGreaterThan 0
        ($slots | Where-Object { "$($_.Name)" -match 'staging' }).Count | Should -BeGreaterThan 0
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.httpsOnly'; Value = $true }
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.siteConfig.minTlsVersion'; Value = '1.2' }
            @{ ResourceType = 'Microsoft.Web/sites'; Path = 'properties.siteConfig.ftpsState'; Value = 'FtpsOnly' }
        ) | Should -BeNullOrEmpty
    }

    It 'puts the staging slot on a plan SKU that supports slots (Standard or higher)' {
        $plans = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/serverfarms')
        $plans.Count | Should -Be 1
        $sku = "$($plans[0].Resource.sku.name)"
        $sku | Should -Match '^(S|P|I)'
        $sku | Should -Not -Match '^(F|B|D)'
        $slots = @(Get-TemplateResources -Template $template -Type 'Microsoft.Web/sites/slots')
        ($slots | Where-Object { "$($_.Name)" -match 'staging' }).Count | Should -BeGreaterThan 0
    }
}
