@{
    Tags            = @('WRITE', 'LAB')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.Network/virtualNetworks'
        'Microsoft.Network/virtualNetworks/virtualNetworkPeerings'
        'Microsoft.Network/networkSecurityGroups'
        'Microsoft.Network/privateDnsZones'
        'Microsoft.Network/privateDnsZones/virtualNetworkLinks'
    )
}
