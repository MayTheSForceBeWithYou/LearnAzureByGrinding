BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a12-r02-set-vm-zone' {
    It 'declares every output in ExpectOutputs' {
        Test-ExpectOutputs -Template $template -Names $manifest.ExpectOutputs | Should -BeNullOrEmpty
    }

    It 'pins the VM and its data disk to zone 3' {
        $vms = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/virtualMachines')
        $vms.Count | Should -Be 1
        $vmZones = @($vms[0].Resource.zones | ForEach-Object { "$_" })
        $vmZones | Should -Contain '3'
        $disks = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/disks')
        $disks.Count | Should -Be 1
        $diskZones = @($disks[0].Resource.zones | ForEach-Object { "$_" })
        $diskZones | Should -Contain '3'
        $vmZones | Should -Be $diskZones
        "$($template.outputs.pinnedZone.value)" | Should -Be '3'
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
