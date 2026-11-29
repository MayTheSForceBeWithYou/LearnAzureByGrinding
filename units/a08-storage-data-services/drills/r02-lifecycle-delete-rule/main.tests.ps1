BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a08-r02-lifecycle-delete-rule' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'deletes blobs under the prefix after N days' {
        $pol = @(Get-TemplateResources -Template $template -Type 'Microsoft.Storage/storageAccounts/managementPolicies')
        $pol.Count | Should -Be 1
        $raw = ConvertTo-Json $pol[0].Resource -Depth 50 -Compress
        $raw | Should -Match 'prefixMatch'
        $raw | Should -Match 'daysAfterModificationGreaterThan'
        $raw | Should -Match "parameters\('prefixMatch'\)|prefixMatch"
        $raw | Should -Match "parameters\('deleteAfterDays'\)|deleteAfterDays"
        $raw | Should -Match 'delete'
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Storage/storageAccounts'; Path = 'properties.allowSharedKeyAccess'; Value = $false }
        ) | Should -BeNullOrEmpty
    }
}
