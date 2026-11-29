@{
    Tags            = @('WRITE')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.Network/virtualNetworks'
        'Microsoft.Network/privateDnsZones'
        'Microsoft.Network/privateDnsZones/virtualNetworkLinks'
        'Microsoft.Network/privateDnsZones/A'
        'Microsoft.Network/privateDnsZones/CNAME'
    )
}
