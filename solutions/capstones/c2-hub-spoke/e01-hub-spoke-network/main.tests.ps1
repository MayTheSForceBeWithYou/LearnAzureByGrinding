BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'c2-e01-hub-spoke-network' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'has a hub 10.100.0.0/16, spokes 10.101.0.0/16 and 10.102.0.0/16, lagb-c2 names, and both-way peering' {
        $vnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks')
        $vnets.Count | Should -Be 3
        foreach ($vnet in $vnets) {
            "$($vnet.Name)" | Should -Match 'lagb-c2'
        }
        $prefixSet = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
        foreach ($vnet in $vnets) {
            foreach ($p in @($vnet.Resource.properties.addressSpace.addressPrefixes)) {
                [void]$prefixSet.Add("$p")
            }
        }
        $prefixSet.Contains('10.100.0.0/16') | Should -BeTrue
        $prefixSet.Contains('10.101.0.0/16') | Should -BeTrue
        $prefixSet.Contains('10.102.0.0/16') | Should -BeTrue
        $peers = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings')
        $peers.Count | Should -Be 4
        foreach ($peer in $peers) {
            $p = $peer.Resource.properties
            "$($p.allowVirtualNetworkAccess)" | Should -Be 'True'
            "$($p.allowGatewayTransit)" | Should -Be 'False'
            "$($p.useRemoteGateways)" | Should -Be 'False'
            "$($p.remoteVirtualNetwork.id)" | Should -Match 'virtualNetworks'
        }
    }

    It 'puts nsg-spoke1 and nsg-spoke2 on the spoke subnets and links hub.lagb.internal to all three VNets' {
        $nsgs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/networkSecurityGroups')
        $nsgNames = @($nsgs | ForEach-Object { "$($_.Name)" })
        ($nsgNames | Where-Object { $_ -match 'nsg-spoke1' }).Count | Should -BeGreaterThan 0
        ($nsgNames | Where-Object { $_ -match 'nsg-spoke2' }).Count | Should -BeGreaterThan 0
        $vnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks')
        $spokeAssoc = 0
        foreach ($vnet in $vnets) {
            $prefixes = @($vnet.Resource.properties.addressSpace.addressPrefixes)
            $isSpoke = ($prefixes -contains '10.101.0.0/16') -or ($prefixes -contains '10.102.0.0/16')
            if (-not $isSpoke) { continue }
            foreach ($subnet in @($vnet.Resource.properties.subnets)) {
                if ("$($subnet.properties.networkSecurityGroup.id)" -match 'networkSecurityGroups') { $spokeAssoc++ }
            }
        }
        $spokeAssoc | Should -BeGreaterOrEqual 2
        $zones = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/privateDnsZones')
        $zones.Count | Should -Be 1
        "$($zones[0].Name)" | Should -Match 'hub\.lagb\.internal'
        "$($zones[0].Resource.location)" | Should -Be 'global'
        $links = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/privateDnsZones/virtualNetworkLinks')
        $links.Count | Should -Be 3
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
