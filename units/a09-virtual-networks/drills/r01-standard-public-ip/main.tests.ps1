BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a09-r01-standard-public-ip' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'is a static Standard IPv4 public IP with course tags' {
        $pips = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/publicIPAddresses')
        $pips.Count | Should -Be 1
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Network/publicIPAddresses'; Path = 'sku.name'; Value = 'Standard' }
            @{ ResourceType = 'Microsoft.Network/publicIPAddresses'; Path = 'properties.publicIPAllocationMethod'; Value = 'Static' }
            @{ ResourceType = 'Microsoft.Network/publicIPAddresses'; Path = 'properties.publicIPAddressVersion'; Value = 'IPv4' }
        ) | Should -BeNullOrEmpty
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $pips[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
