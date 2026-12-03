BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a13-e04-broken-aci-ports' {
    It 'still declares a Linux public ACI group named aci-a13e04-* with uniqueString and a container port 80' {
        $groups = @(Get-TemplateResources -Template $template -Type 'Microsoft.ContainerInstance/containerGroups')
        $groups.Count | Should -Be 1
        "$($groups[0].Name)" | Should -Match 'aci-a13e04'
        "$($groups[0].Name)" | Should -Match 'uniqueString'
        "$($groups[0].Resource.properties.osType)" | Should -Be 'Linux'
        "$($groups[0].Resource.properties.ipAddress.type)" | Should -Be 'Public'
        $containers = @($groups[0].Resource.properties.containers)
        $containers.Count | Should -BeGreaterThan 0
        $cPorts = @($containers[0].properties.ports)
        ($cPorts | Where-Object { "$($_.port)" -eq '80' }).Count | Should -BeGreaterThan 0
    }

    It 'exposes group public IP port 80 to match the container port' {
        $groups = @(Get-TemplateResources -Template $template -Type 'Microsoft.ContainerInstance/containerGroups')
        $ipPorts = @($groups[0].Resource.properties.ipAddress.ports)
        ($ipPorts | Where-Object { "$($_.port)" -eq '80' }).Count | Should -BeGreaterThan 0
        ($ipPorts | Where-Object { "$($_.port)" -eq '8080' }).Count | Should -Be 0
        $containers = @($groups[0].Resource.properties.containers)
        $cPorts = @($containers[0].properties.ports | ForEach-Object { [int]$_.port })
        foreach ($p in $ipPorts) {
            $cPorts | Should -Contain ([int]$p.port)
        }
    }
}
