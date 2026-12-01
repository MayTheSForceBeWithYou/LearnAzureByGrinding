BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a12-e03-vmss-across-zones' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'creates Flexible VMSS vmss-a12e03-* Standard_B1s capacity 2 in zones 1 and 2' {
        $sets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/virtualMachineScaleSets')
        $sets.Count | Should -Be 1
        "$($sets[0].Name)" | Should -Match 'vmss-a12e03'
        "$($sets[0].Resource.properties.orchestrationMode)" | Should -Be 'Flexible'
        "$($sets[0].Resource.sku.name)" | Should -Be 'Standard_B1s'
        "$($sets[0].Resource.sku.capacity)" | Should -Be '2'
        $zones = @($sets[0].Resource.zones | ForEach-Object { "$_" })
        $zones | Should -Contain '1'
        $zones | Should -Contain '2'
        $vnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks')
        $vnets.Count | Should -BeGreaterThan 0
        $autoscales = @(Get-TemplateResources -Template $template -Type 'Microsoft.Insights/autoscalesettings')
        $autoscales.Count | Should -Be 0
        $tagsJson = $sets[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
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
