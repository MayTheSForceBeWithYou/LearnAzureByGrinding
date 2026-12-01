BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a13-e01-container-registry' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'is ACR Basic named lagbacra13e01* with admin user off and public network access Enabled' {
        $regs = @(Get-TemplateResources -Template $template -Type 'Microsoft.ContainerRegistry/registries')
        $regs.Count | Should -Be 1
        "$($regs[0].Name)" | Should -Match 'lagbacra13e01'
        "$($regs[0].Name)" | Should -Not -Match '-'
        "$($regs[0].Resource.sku.name)" | Should -Be 'Basic'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.ContainerRegistry/registries'; Path = 'properties.adminUserEnabled'; Value = $false }
            @{ ResourceType = 'Microsoft.ContainerRegistry/registries'; Path = 'properties.publicNetworkAccess'; Value = 'Enabled' }
        ) | Should -BeNullOrEmpty
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = $regs[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
