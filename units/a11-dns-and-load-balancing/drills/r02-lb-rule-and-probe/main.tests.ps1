BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a11-r02-lb-rule-and-probe' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'adds a TCP probe and rule on port 5000' {
        $lbs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/loadBalancers')
        $lbs.Count | Should -Be 1
        $probes = @($lbs[0].Resource.properties.probes)
        $probes.Count | Should -Be 1
        "$($probes[0].properties.port)" | Should -Be '5000'
        "$($probes[0].properties.protocol)" | Should -Be 'Tcp'
        $rules = @($lbs[0].Resource.properties.loadBalancingRules)
        $rule5000 = @($rules | Where-Object {
                "$($_.properties.frontendPort)" -eq '5000' -and "$($_.properties.backendPort)" -eq '5000'
            })
        $rule5000.Count | Should -BeGreaterThan 0
        "$($rule5000[0].properties.protocol)" | Should -Be 'Tcp'
        $probeId = "$($rule5000[0].properties.probe.id)"
        $probeName = "$($probes[0].name)"
        $byResourceId = ($probeId -match 'resourceId\(') -and ($probeId -match 'probes')
        $byName = [bool]$probeName -and ($probeId.IndexOf($probeName, [System.StringComparison]::OrdinalIgnoreCase) -ge 0)
        ($byResourceId -or $byName) | Should -BeTrue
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
