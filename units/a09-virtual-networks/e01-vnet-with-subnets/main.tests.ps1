BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a09-e01-vnet-with-subnets' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'declares one /16 VNet with two inline subnets, each tied to an empty NSG, and course tags' {
        $vnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks')
        $vnets.Count | Should -Be 1
        $childSubnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks/subnets')
        $childSubnets.Count | Should -Be 0
        $prefixes = @($vnets[0].Resource.properties.addressSpace.addressPrefixes)
        $prefixes.Count | Should -Be 1
        "$($prefixes[0])" | Should -Match '/16$'
        $inline = @($vnets[0].Resource.properties.subnets)
        $inline.Count | Should -Be 2
        foreach ($subnet in $inline) {
            $nsgId = "$($subnet.properties.networkSecurityGroup.id)"
            $nsgId | Should -Match 'networkSecurityGroups'
        }
        $nsgs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/networkSecurityGroups')
        $nsgs.Count | Should -Be 2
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
