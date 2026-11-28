BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a09-e04-route-table-udr' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'sends 0.0.0.0/0 to a private VirtualAppliance hop, sets disableBgpRoutePropagation, and associates one subnet' {
        $tables = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/routeTables')
        $tables.Count | Should -Be 1
        $props = $tables[0].Resource.properties
        $null -ne $props.disableBgpRoutePropagation | Should -BeTrue
        $routes = @($props.routes)
        $def = @($routes | Where-Object {
                "$($_.properties.addressPrefix)" -eq '0.0.0.0/0' -or "$($_.properties.addressPrefix)" -eq '0.0.0.0/0'
            })
        if (-not $def.Count) {
            $def = @($routes | Where-Object { "$($_.properties.addressPrefix)" -match '^0\.0\.0\.0/0$' })
        }
        $def.Count | Should -BeGreaterThan 0
        "$($def[0].properties.nextHopType)" | Should -Be 'VirtualAppliance'
        $hop = "$($def[0].properties.nextHopIpAddress)"
        $hop | Should -Match '^(10\.|172\.(1[6-9]|2[0-9]|3[0-1])\.|192\.168\.)'
        $vnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks')
        $vnets.Count | Should -BeGreaterThan 0
        $associated = 0
        foreach ($vnet in $vnets) {
            foreach ($subnet in @($vnet.Resource.properties.subnets)) {
                $rt = "$($subnet.properties.routeTable.id)"
                if ($rt -match 'routeTables') { $associated++ }
            }
        }
        $associated | Should -BeGreaterThan 0
        $nsgs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/networkSecurityGroups')
        $nsgs.Count | Should -BeGreaterThan 0
        foreach ($nsg in $nsgs) {
            $rules = $nsg.Resource.properties.securityRules
            if ($null -ne $rules) { @($rules).Count | Should -Be 0 }
        }
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $tables[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
