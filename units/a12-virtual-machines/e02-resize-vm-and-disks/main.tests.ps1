BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a12-e02-resize-vm-and-disks' {
    It 'still declares the VM and data disk' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'has the change listed in ExpectProperties' {
        Test-ExpectProperties -Template $template -Expect $manifest.ExpectProperties | Should -BeNullOrEmpty
    }

    It 'resizes vm-a12e02-* to Standard_B2s and disk-a12e02-data to StandardSSD_LRS 128 GB without breaking zone placement' {
        $vms = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/virtualMachines')
        $vms.Count | Should -Be 1
        "$($vms[0].Name)" | Should -Match 'vm-a12e02'
        "$($vms[0].Resource.properties.hardwareProfile.vmSize)" | Should -Be 'Standard_B2s'
        $vmZones = @($vms[0].Resource.zones)
        $disks = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/disks')
        $disks.Count | Should -Be 1
        "$($disks[0].Name)" | Should -Match 'disk-a12e02-data'
        "$($disks[0].Resource.sku.name)" | Should -Be 'StandardSSD_LRS'
        "$($disks[0].Resource.properties.diskSizeGB)" | Should -Be '128'
        $diskZones = @($disks[0].Resource.zones)
        $vmZones.Count | Should -BeGreaterThan 0
        $diskZones.Count | Should -BeGreaterThan 0
        @($vmZones | ForEach-Object { "$_" }) | Should -Be @($diskZones | ForEach-Object { "$_" })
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
