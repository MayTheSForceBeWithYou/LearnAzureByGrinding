BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a11-r01-add-dns-record' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'adds a TXT or SRV record on the given zone with TTL 3600' {
        $txt = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/dnsZones/TXT')
        $srv = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/dnsZones/SRV')
        ($txt.Count + $srv.Count) | Should -BeGreaterThan 0
        $records = @($txt) + @($srv)
        $props = ConvertTo-Json $records[0].Resource.properties -Depth 8 -Compress
        $props | Should -Match '3600'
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
