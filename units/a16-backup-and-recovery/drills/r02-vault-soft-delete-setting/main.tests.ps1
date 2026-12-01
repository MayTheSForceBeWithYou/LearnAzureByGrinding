BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a16-r02-vault-soft-delete-setting' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'sets Recovery Services vault soft delete Enabled with 14-day retention on the given vault' {
        Test-ExpectProperties -Template $template -Expect $manifest.ExpectProperties | Should -BeNullOrEmpty
        $rsv = @(Get-TemplateResources -Template $template -Type 'Microsoft.RecoveryServices/vaults')
        $rsv.Count | Should -Be 1
        $rsvJson = ConvertTo-Json $rsv[0].Resource -Depth 8 -Compress
        $rsvJson | Should -Match "parameters\('vaultName'\)"
        $cfg = @(Get-TemplateResources -Template $template -Type 'Microsoft.RecoveryServices/vaults/backupconfig')
        $cfg.Count | Should -Be 1
        "$($cfg[0].Name)" | Should -Match 'vaultconfig'
        $tagParam = $template.parameters.tags
        $tagParam | Should -Not -BeNullOrEmpty
        $tagDefault = $tagParam.defaultValue
        $tagDefault | Should -Not -BeNullOrEmpty
        if ($tagDefault -is [System.Collections.IDictionary]) {
            @($tagDefault.Keys | Where-Object { $_ -ieq 'course' }).Count | Should -Be 1
        } else {
            ($tagDefault | ConvertTo-Json -Compress) | Should -Match 'course'
        }
        $tagsJson = ConvertTo-Json $rsv[0].Resource.tags -Depth 8 -Compress
        $usesParam = $tagsJson -match "parameters\('tags'\)"
        $usesUnion = $tagsJson -match 'union\('
        ($usesParam -or $usesUnion) | Should -BeTrue
    }
}
