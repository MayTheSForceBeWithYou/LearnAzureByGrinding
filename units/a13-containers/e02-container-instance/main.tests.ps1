BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a13-e02-container-instance' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'is Linux ACI named aci-a13e02-* with helloworld, 1 vCPU, 1.5 GB, public TCP 80, OnFailure' {
        $groups = @(Get-TemplateResources -Template $template -Type 'Microsoft.ContainerInstance/containerGroups')
        $groups.Count | Should -Be 1
        "$($groups[0].Name)" | Should -Match 'aci-a13e02'
        "$($groups[0].Resource.properties.osType)" | Should -Be 'Linux'
        "$($groups[0].Resource.properties.restartPolicy)" | Should -Be 'OnFailure'
        "$($groups[0].Resource.properties.ipAddress.type)" | Should -Be 'Public'
        $ipPorts = @($groups[0].Resource.properties.ipAddress.ports)
        $ip80 = @($ipPorts | Where-Object { "$($_.port)" -eq '80' })
        $ip80.Count | Should -BeGreaterThan 0
        $containers = @($groups[0].Resource.properties.containers)
        $containers.Count | Should -BeGreaterThan 0
        "$($containers[0].properties.image)" | Should -Match 'mcr\.microsoft\.com/azuredocs/aci-helloworld'
        $cpu = [decimal]"$($containers[0].properties.resources.requests.cpu)"
        $cpu | Should -Be 1
        $memRaw = "$($containers[0].properties.resources.requests.memoryInGB)"
        $memOk = ($memRaw -eq '1.5') -or ($memRaw -match "json\('1\.5'\)") -or ($memRaw -match "float\('1\.5'\)")
        $memOk | Should -BeTrue
        $cPorts = @($containers[0].properties.ports)
        ($cPorts | Where-Object { "$($_.port)" -eq '80' }).Count | Should -BeGreaterThan 0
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
