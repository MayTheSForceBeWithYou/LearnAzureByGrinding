BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a11-e01-private-dns-zone' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'creates corp.lagb.internal, links vnet-a11e01-* without auto-registration, and has app01, db01, and web CNAME' {
        $zones = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/privateDnsZones')
        $zones.Count | Should -Be 1
        "$($zones[0].Name)" | Should -Match 'corp\.lagb\.internal'
        "$($zones[0].Resource.location)" | Should -Be 'global'
        $vnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks')
        $vnets.Count | Should -Be 1
        "$($vnets[0].Name)" | Should -Match 'vnet-a11e01'
        $prefixes = @($vnets[0].Resource.properties.addressSpace.addressPrefixes)
        $prefixes | Should -Contain '10.11.0.0/16'
        $links = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/privateDnsZones/virtualNetworkLinks')
        $links.Count | Should -BeGreaterThan 0
        $reg = "$($links[0].Resource.properties.registrationEnabled)"
        $reg | Should -Match '^(False|false)$'
        "$($links[0].Resource.properties.virtualNetwork.id)" | Should -Match 'virtualNetworks'
        $aRecords = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/privateDnsZones/A')
        $aNames = @($aRecords | ForEach-Object { "$($_.Name)" })
        ($aNames | Where-Object { $_ -match 'app01' }).Count | Should -BeGreaterThan 0
        ($aNames | Where-Object { $_ -match 'db01' }).Count | Should -BeGreaterThan 0
        $cnames = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/privateDnsZones/CNAME')
        $cnames.Count | Should -BeGreaterThan 0
        ($cnames | Where-Object { "$($_.Name)" -match 'web' }).Count | Should -BeGreaterThan 0
        $cnameTarget = ConvertTo-Json $cnames[0].Resource.properties -Depth 8 -Compress
        $cnameTarget | Should -Match 'app01\.corp\.lagb\.internal'
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $zones[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
