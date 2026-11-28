BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a10-e02-shadowed-allow-rule' {
    It 'still declares an NSG with inbound 443 rules' {
        $nsgs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/networkSecurityGroups')
        $nsgs.Count | Should -Be 1
        $rules = @($nsgs[0].Resource.properties.securityRules)
        $https = @($rules | Where-Object { "$($_.properties.destinationPortRange)" -eq '443' })
        $https.Count | Should -BeGreaterThan 0
    }

    It 'does not let a deny at a lower priority number shadow the HTTPS allow' {
        $nsgs = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/networkSecurityGroups')
        $rules = @($nsgs[0].Resource.properties.securityRules)
        $httpsAllow = @($rules | Where-Object {
                "$($_.properties.destinationPortRange)" -eq '443' -and
                "$($_.properties.access)" -eq 'Allow' -and
                "$($_.properties.direction)" -eq 'Inbound'
            })
        $httpsAllow.Count | Should -BeGreaterThan 0
        $allowPri = [int]$httpsAllow[0].properties.priority
        $shadow = @($rules | Where-Object {
                "$($_.properties.destinationPortRange)" -eq '443' -and
                "$($_.properties.access)" -eq 'Deny' -and
                "$($_.properties.direction)" -eq 'Inbound' -and
                ([int]$_.properties.priority) -lt $allowPri
            })
        $shadow.Count | Should -Be 0
    }
}
