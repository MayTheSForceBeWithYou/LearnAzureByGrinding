BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a12-e04-broken-zone-disk-attach' {
    It 'still declares zonal VM vm-a12e04-* and data disk disk-a12e04-data' {
        $vms = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/virtualMachines')
        $vms.Count | Should -Be 1
        "$($vms[0].Name)" | Should -Match 'vm-a12e04'
        @($vms[0].Resource.zones).Count | Should -BeGreaterThan 0
        $disks = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/disks')
        $disks.Count | Should -Be 1
        "$($disks[0].Name)" | Should -Match 'disk-a12e04-data'
        @($disks[0].Resource.zones).Count | Should -BeGreaterThan 0
    }

    It 'places the VM and its data disk in the same availability zone' {
        $vms = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/virtualMachines')
        $disks = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/disks')
        $vmZones = @($vms[0].Resource.zones | ForEach-Object { "$_" })
        $diskZones = @($disks[0].Resource.zones | ForEach-Object { "$_" })
        $vmZones.Count | Should -BeGreaterThan 0
        $diskZones.Count | Should -BeGreaterThan 0
        $vmZones | Should -Be $diskZones
        ($vmZones -contains '1' -and $diskZones -contains '2') | Should -BeFalse
    }
}
