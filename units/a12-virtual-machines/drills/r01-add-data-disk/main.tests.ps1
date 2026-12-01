BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a12-r01-add-data-disk' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'adds a 16 GB data disk named disk-a12r01-* and attaches it to the given VM' {
        $disks = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/disks')
        $disks.Count | Should -Be 1
        "$($disks[0].Name)" | Should -Match 'disk-a12r01'
        "$($disks[0].Resource.properties.diskSizeGB)" | Should -Be '16'
        $vms = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/virtualMachines')
        $vms.Count | Should -Be 1
        $dataDisks = @($vms[0].Resource.properties.storageProfile.dataDisks)
        $dataDisks.Count | Should -Be 1
        "$($dataDisks[0].createOption)" | Should -Match 'Attach'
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
