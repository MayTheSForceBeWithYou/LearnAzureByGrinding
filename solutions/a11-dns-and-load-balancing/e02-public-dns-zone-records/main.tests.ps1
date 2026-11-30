BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a11-e02-public-dns-zone-records' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'creates public zone lagb-a11.net with www A, mail MX preference 10, a TXT record, and TTL 3600' {
        $zones = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/dnsZones')
        $zones.Count | Should -Be 1
        "$($zones[0].Name)" | Should -Match 'lagb-a11\.net'
        "$($zones[0].Resource.location)" | Should -Be 'global'
        $aRecords = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/dnsZones/A')
        ($aRecords | Where-Object { "$($_.Name)" -match 'www' }).Count | Should -BeGreaterThan 0
        foreach ($rec in $aRecords) {
            $ttl = $rec.Resource.properties.TTL
            if ($null -eq $ttl) { $ttl = $rec.Resource.properties.ttl }
            "$ttl" | Should -Be '3600'
        }
        $mx = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/dnsZones/MX')
        ($mx | Where-Object { "$($_.Name)" -match 'mail' }).Count | Should -BeGreaterThan 0
        $mxJson = ConvertTo-Json $mx[0].Resource.properties -Depth 8 -Compress
        $mxJson | Should -Match '3600'
        $mxJson | Should -Match '"preference"\s*:\s*10'
        $txt = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/dnsZones/TXT')
        $txt.Count | Should -BeGreaterThan 0
        $txtJson = ConvertTo-Json $txt[0].Resource.properties -Depth 8 -Compress
        $txtJson | Should -Match '3600'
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
