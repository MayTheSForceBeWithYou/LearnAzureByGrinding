@{
    Tags            = @('DRILL')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.Network/bastionHosts'
        'Microsoft.Network/virtualNetworks/subnets'
    )
}
