@{
    Tags            = @('WRITE', 'LAB')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.Network/dnsZones'
        'Microsoft.Network/dnsZones/A'
        'Microsoft.Network/dnsZones/MX'
        'Microsoft.Network/dnsZones/TXT'
    )
}
