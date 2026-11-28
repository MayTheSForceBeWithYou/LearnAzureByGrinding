BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a10-r02-bastion-developer' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'is a Basic Bastion on AzureBastionSubnet using the given public IP' {
        $subs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks/subnets')
        $subs.Count | Should -BeGreaterThan 0
        $bastionSubnet = @($subs | Where-Object { "$($_.Name)" -match 'AzureBastionSubnet' })
        $bastionSubnet.Count | Should -Be 1
        $hosts = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/bastionHosts')
        $hosts.Count | Should -Be 1
        "$($hosts[0].Resource.sku.name)" | Should -Be 'Basic'
        $ipcs = @($hosts[0].Resource.properties.ipConfigurations)
        $ipcs.Count | Should -BeGreaterThan 0
        "$($ipcs[0].properties.publicIPAddress.id)" | Should -Match 'publicIpId|publicIPAddresses|parameters'
        @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/publicIPAddresses').Count | Should -Be 0
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $hosts[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
