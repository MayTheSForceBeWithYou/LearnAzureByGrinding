BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a10-e01-nsg-with-asgs' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'allows 443 to the web ASG from VirtualNetwork and 1433 from web ASG to db ASG, with no star inbound source' {
        $asgs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/applicationSecurityGroups')
        $asgs.Count | Should -Be 2
        $nsgs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/networkSecurityGroups')
        $nsgs.Count | Should -BeGreaterThan 0
        $rules = @()
        foreach ($nsg in $nsgs) { $rules += @($nsg.Resource.properties.securityRules) }
        $rules.Count | Should -BeGreaterThan 0
        $https = @($rules | Where-Object {
                "$($_.properties.destinationPortRange)" -eq '443' -and "$($_.properties.access)" -eq 'Allow'
            })
        $https.Count | Should -BeGreaterThan 0
        "$($https[0].properties.sourceAddressPrefix)" | Should -Match 'VirtualNetwork'
        $sql = @($rules | Where-Object {
                "$($_.properties.destinationPortRange)" -eq '1433' -and "$($_.properties.access)" -eq 'Allow'
            })
        $sql.Count | Should -BeGreaterThan 0
        $sqlSrc = $sql[0].properties.sourceApplicationSecurityGroups
        $sqlDst = $sql[0].properties.destinationApplicationSecurityGroups
        @($sqlSrc).Count | Should -BeGreaterThan 0
        @($sqlDst).Count | Should -BeGreaterThan 0
        $httpsDst = $https[0].properties.destinationApplicationSecurityGroups
        @($httpsDst).Count | Should -BeGreaterThan 0
        foreach ($rule in $rules) {
            if ("$($rule.properties.direction)" -ne 'Inbound') { continue }
            $src = "$($rule.properties.sourceAddressPrefix)"
            $src | Should -Not -Be '*'
            $src | Should -Not -Be 'Any'
            $src | Should -Not -Be '0.0.0.0/0'
        }
        $vnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks')
        $vnets.Count | Should -BeGreaterThan 0
        $assoc = 0
        foreach ($vnet in $vnets) {
            foreach ($subnet in @($vnet.Resource.properties.subnets)) {
                if ("$($subnet.properties.networkSecurityGroup.id)" -match 'networkSecurityGroups') { $assoc++ }
            }
        }
        $assoc | Should -BeGreaterThan 0
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $nsgs[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
