BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry
}

Describe 'a09-r02-add-subnet' {
    It 'declares every resource type in ExpectResources' {
        Test-ExpectResources -Template $template -Types $manifest.ExpectResources | Should -BeNullOrEmpty
    }

    It 'adds one subnet associated with the given NSG' {
        $subnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks/subnets')
        $subnets.Count | Should -Be 1
        $nsgRef = "$($subnets[0].Resource.properties.networkSecurityGroup.id)"
        $nsgRef | Should -Match 'networkSecurityGroups'
        $nsgRef | Should -Match "parameters\('nsgName'\)|nsgName"
    }
}
