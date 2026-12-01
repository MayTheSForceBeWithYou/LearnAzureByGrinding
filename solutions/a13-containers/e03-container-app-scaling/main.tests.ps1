BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a13-e03-container-app-scaling' {
    It 'still declares the environment and the container app' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'has the change listed in ExpectProperties' {
        Test-ExpectProperties -Template $template -Expect $manifest.ExpectProperties | Should -BeNullOrEmpty
    }

    It 'keeps Consumption, quickstart image, target port 80, and an HTTP scale rule at concurrentRequests 50' {
        $envs = @(Get-TemplateResources -Template $template -Type 'Microsoft.App/managedEnvironments')
        $envs.Count | Should -Be 1
        "$($envs[0].Name)" | Should -Match 'cae-a13e03'
        $apps = @(Get-TemplateResources -Template $template -Type 'Microsoft.App/containerApps')
        $apps.Count | Should -Be 1
        "$($apps[0].Name)" | Should -Match 'ca-a13e03'
        "$($apps[0].Resource.properties.configuration.ingress.targetPort)" | Should -Be '80'
        "$($apps[0].Resource.identity.type)" | Should -Match 'SystemAssigned'
        $containers = @($apps[0].Resource.properties.template.containers)
        $containers.Count | Should -BeGreaterThan 0
        $image = if ($containers[0].image) { $containers[0].image } else { $containers[0].properties.image }
        "$image" | Should -Match 'mcr\.microsoft\.com/k8se/quickstart'
        $scale = $apps[0].Resource.properties.template.scale
        [int]"$($scale.minReplicas)" | Should -Be 0
        [int]"$($scale.maxReplicas)" | Should -Be 5
        $rules = @($scale.rules)
        $http50 = @($rules | Where-Object {
                $meta = $_.http.metadata
                if (-not $meta) { return $false }
                "$($meta.concurrentRequests)" -eq '50'
            })
        $http50.Count | Should -BeGreaterThan 0
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $apps[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
