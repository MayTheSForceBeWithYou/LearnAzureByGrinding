BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a12-e01-linux-vm-auto-shutdown' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'creates Linux VM vm-a12e01-* B1s, Ubuntu 22.04 gen2, VNet 10.12.0.0/16, no public IP, SSH, 32 GB data disk, auto-shutdown 1900 Pacific' {
        $vms = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/virtualMachines')
        $vms.Count | Should -Be 1
        "$($vms[0].Name)" | Should -Match 'vm-a12e01'
        "$($vms[0].Resource.properties.hardwareProfile.vmSize)" | Should -Be 'Standard_B1s'
        $img = $vms[0].Resource.properties.storageProfile.imageReference
        "$($img.publisher)" | Should -Match 'Canonical'
        "$($img.offer)" | Should -Match '0001-com-ubuntu-server-jammy'
        "$($img.sku)" | Should -Match '22_04-lts-gen2'
        $linux = $vms[0].Resource.properties.osProfile.linuxConfiguration
        "$($linux.disablePasswordAuthentication)" | Should -Match '^(True|true)$'
        @($linux.ssh.publicKeys).Count | Should -BeGreaterThan 0
        "$($linux.ssh.publicKeys[0].keyData)" | Should -Match "parameters\('sshPublicKey'\)"
        $nicsOnVm = @($vms[0].Resource.properties.networkProfile.networkInterfaces)
        $nicsOnVm.Count | Should -Be 1
        $vnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks')
        $vnets.Count | Should -Be 1
        "$($vnets[0].Name)" | Should -Match 'vnet-a12e01'
        @($vnets[0].Resource.properties.addressSpace.addressPrefixes) | Should -Contain '10.12.0.0/16'
        $nics = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/networkInterfaces')
        $nics.Count | Should -Be 1
        $ipcfg = ConvertTo-Json $nics[0].Resource.properties.ipConfigurations -Depth 8 -Compress
        $ipcfg | Should -Not -Match 'publicIPAddress'
        $pips = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/publicIPAddresses')
        $pips.Count | Should -Be 0
        $disks = @(Get-TemplateResources -Template $template -Type 'Microsoft.Compute/disks')
        $disks.Count | Should -Be 1
        "$($disks[0].Name)" | Should -Match 'disk-a12e01-data'
        "$($disks[0].Resource.properties.diskSizeGB)" | Should -Be '32'
        $dataDisks = @($vms[0].Resource.properties.storageProfile.dataDisks)
        $dataDisks.Count | Should -Be 1
        $sched = @(Get-TemplateResources -Template $template -Type 'Microsoft.DevTestLab/schedules')
        $sched.Count | Should -Be 1
        "$($sched[0].Name)" | Should -Match 'shutdown-computevm-'
        "$($sched[0].Resource.properties.dailyRecurrence.time)" | Should -Be '1900'
        "$($sched[0].Resource.properties.timeZoneId)" | Should -Be 'Pacific Standard Time'
        "$($sched[0].Resource.properties.status)" | Should -Be 'Enabled'
        "$($sched[0].Resource.properties.taskType)" | Should -Be 'ComputeVmShutdownTask'
        $tagsJson = $vms[0].Resource.tags | ConvertTo-Json -Depth 8 -Compress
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
