BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a15-r02-action-group-receiver' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'declares a global action group with an example.com email receiver bound to parameters' {
        $groups = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/actionGroups')
        $groups.Count | Should -Be 1
        $groupJson = ConvertTo-Json $groups[0].Resource -Depth 8 -Compress
        $groupJson | Should -Match "parameters\('groupName'\)"
        "$($groups[0].Resource.location)" | Should -Be 'global'
        "$($groups[0].Resource.properties.enabled)" | Should -Be 'True'
        $short = "$($groups[0].Resource.properties.groupShortName)"
        $short.Length | Should -BeLessOrEqual 12
        $receivers = @($groups[0].Resource.properties.emailReceivers)
        $receivers.Count | Should -BeGreaterThan 0
        $named = @($receivers | Where-Object { "$($_.name)" -eq 'ops-email' -or "$($_.Name)" -eq 'ops-email' })
        $pick = if ($named.Count) { $named[0] } else { $receivers[0] }
        $emailJson = ConvertTo-Json $pick -Depth 6 -Compress
        $emailJson | Should -Match "parameters\('emailAddress'\)"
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
