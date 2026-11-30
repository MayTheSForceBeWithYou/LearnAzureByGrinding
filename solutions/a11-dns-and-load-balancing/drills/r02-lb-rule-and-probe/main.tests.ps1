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
        $probes = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/loadBalancers/probes')
        $probes.Count | Should -BeGreaterThan 0
        $probe5000 = @($probes | Where-Object { "$($_.Resource.properties.port)" -eq '5000' })
        $probe5000.Count | Should -BeGreaterThan 0
        "$($probe5000[0].Resource.properties.protocol)" | Should -Be 'Tcp'
        $rules = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/loadBalancers/loadBalancingRules')
        $rules.Count | Should -BeGreaterThan 0
        $rule5000 = @($rules | Where-Object {
                "$($_.Resource.properties.frontendPort)" -eq '5000' -and "$($_.Resource.properties.backendPort)" -eq '5000'
            })
        $rule5000.Count | Should -BeGreaterThan 0
        "$($rule5000[0].Resource.properties.protocol)" | Should -Be 'Tcp'
        "$($rule5000[0].Resource.properties.probe.id)" | Should -Match 'probes'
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
