@{
    Tags            = @('WRITE')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.Storage/storageAccounts'
        'Microsoft.Network/privateEndpoints'
        'Microsoft.Network/privateDnsZones'
        'Microsoft.Network/privateDnsZones/virtualNetworkLinks'
        'Microsoft.Network/privateEndpoints/privateDnsZoneGroups'
        'Microsoft.Network/virtualNetworks'
        'Microsoft.Network/networkSecurityGroups'
    )
}
