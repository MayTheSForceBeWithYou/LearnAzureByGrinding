BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a10-r01-nsg-deny-rule' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'adds one inbound Deny at the given priority' {
        $rules = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/networkSecurityGroups/securityRules')
        $rules.Count | Should -Be 1
        Test-ExpectProperties -Template $template -Expect @(
            @{ ResourceType = 'Microsoft.Network/networkSecurityGroups/securityRules'; Path = 'properties.direction'; Value = 'Inbound' }
            @{ ResourceType = 'Microsoft.Network/networkSecurityGroups/securityRules'; Path = 'properties.access'; Value = 'Deny' }
        ) | Should -BeNullOrEmpty
        $pri = "$($rules[0].Resource.properties.priority)"
        ($pri -match "parameters\\('rulePriority'\\)" -or $pri -match 'rulePriority' -or $pri -match '^[0-9]+$') | Should -BeTrue
    }
}
