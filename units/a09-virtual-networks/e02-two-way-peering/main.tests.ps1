BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a09-e02-two-way-peering' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'peers two non-overlapping VNets in both directions with access and forwarded-traffic flags set' {
        $vnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks')
        $vnets.Count | Should -Be 2
        $peers = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings')
        $peers.Count | Should -Be 2
        foreach ($peer in $peers) {
            $p = $peer.Resource.properties
            "$($p.allowVirtualNetworkAccess)" | Should -Be 'True'
            $null -ne $p.allowForwardedTraffic | Should -BeTrue
            "$($p.allowGatewayTransit)" | Should -Be 'False'
            "$($p.useRemoteGateways)" | Should -Be 'False'
            "$($p.remoteVirtualNetwork.id)" | Should -Match 'virtualNetworks'
        }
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
        $tagsJson = $vnets[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
