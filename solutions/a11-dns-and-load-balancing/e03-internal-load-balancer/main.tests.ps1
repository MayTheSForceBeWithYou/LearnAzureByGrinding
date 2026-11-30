BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a11-e03-internal-load-balancer' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'is a Standard internal LB named lbi-a11e03-* with frontend 10.11.1.10, bepool-app, and TCP 8080 probe and rule' {
        $lbs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/loadBalancers')
        $lbs.Count | Should -Be 1
        "$($lbs[0].Name)" | Should -Match 'lbi-a11e03'
        "$($lbs[0].Resource.sku.name)" | Should -Be 'Standard'
        $frontends = @($lbs[0].Resource.properties.frontendIPConfigurations)
        $frontends.Count | Should -BeGreaterThan 0
        "$($frontends[0].properties.privateIPAddress)" | Should -Be '10.11.1.10'
        $null -eq $frontends[0].properties.publicIPAddress | Should -BeTrue
        "$($frontends[0].properties.subnet.id)" | Should -Match 'subnets'
        $pools = @($lbs[0].Resource.properties.backendAddressPools)
        $childPools = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/loadBalancers/backendAddressPools')
        $poolNames = @($pools | ForEach-Object { "$($_.name)" }) + @($childPools | ForEach-Object { "$($_.Name)" })
        ($poolNames | Where-Object { $_ -match 'bepool-app' }).Count | Should -BeGreaterThan 0
        $probes = @($lbs[0].Resource.properties.probes)
        $childProbes = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/loadBalancers/probes')
        $allProbes = @($probes) + @($childProbes | ForEach-Object { $_.Resource })
        $tcp8080 = @($allProbes | Where-Object {
                $p = if ($_.properties) { $_.properties } else { $_ }
                "$($p.protocol)" -eq 'Tcp' -and "$($p.port)" -eq '8080'
            })
        if (-not $tcp8080.Count) {
            $tcp8080 = @($allProbes | Where-Object {
                    "$($_.properties.protocol)" -eq 'Tcp' -and "$($_.properties.port)" -eq '8080'
                })
        }
        $tcp8080.Count | Should -BeGreaterThan 0
        $rules = @($lbs[0].Resource.properties.loadBalancingRules)
        $childRules = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/loadBalancers/loadBalancingRules')
        $allRules = @($rules) + @($childRules | ForEach-Object { $_.Resource })
        $rule8080 = @($allRules | Where-Object {
                $p = if ($_.properties) { $_.properties } else { $_ }
                "$($p.protocol)" -eq 'Tcp' -and "$($p.frontendPort)" -eq '8080' -and "$($p.backendPort)" -eq '8080'
            })
        $rule8080.Count | Should -BeGreaterThan 0
        $vnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks')
        $vnets.Count | Should -BeGreaterThan 0
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $lbs[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
