BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a13-r01-aci-environment-variable' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'adds environment variable APP_MODE=drill on the given ACI group' {
        $groups = @(Get-TemplateResources -Template $template -Type 'Microsoft.ContainerInstance/containerGroups')
        $groups.Count | Should -Be 1
        $containers = @($groups[0].Resource.properties.containers)
        $containers.Count | Should -BeGreaterThan 0
        $envVars = @($containers[0].properties.environmentVariables)
        $appMode = @($envVars | Where-Object {
                "$($_.name)" -eq 'APP_MODE' -and "$($_.value)" -eq 'drill'
            })
        $appMode.Count | Should -BeGreaterThan 0
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $groups[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
