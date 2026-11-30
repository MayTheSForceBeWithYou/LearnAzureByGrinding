BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a11-e04-broken-health-probe' {
    It 'still declares a Standard load balancer with a 443 rule and a probe' {
        $lbs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/loadBalancers')
        $lbs.Count | Should -Be 1
        "$($lbs[0].Resource.sku.name)" | Should -Be 'Standard'
        $rules = @($lbs[0].Resource.properties.loadBalancingRules)
        $https = @($rules | Where-Object { "$($_.properties.backendPort)" -eq '443' })
        $https.Count | Should -BeGreaterThan 0
        @($lbs[0].Resource.properties.probes).Count | Should -BeGreaterThan 0
    }

    It 'uses a probe port that matches the rule backend port 443' {
        $lbs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/loadBalancers')
        $rules = @($lbs[0].Resource.properties.loadBalancingRules)
        $https = @($rules | Where-Object { "$($_.properties.backendPort)" -eq '443' })
        $https.Count | Should -BeGreaterThan 0
        $backendPort = [int]$https[0].properties.backendPort
        $probes = @($lbs[0].Resource.properties.probes)
        $match = @($probes | Where-Object { [int]$_.properties.port -eq $backendPort })
        $match.Count | Should -BeGreaterThan 0
        @($probes | Where-Object { [int]$_.properties.port -eq 8443 }).Count | Should -Be 0
    }
}
