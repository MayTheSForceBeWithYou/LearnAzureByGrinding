targetScope = 'resourceGroup'

@description('Azure region for non-global resources. lab-up overlays .lab-env.json location; do not hard-code a region here.')
param location string = resourceGroup().location

@description('Course tags from lab-up (New-LabTags).')
param tags object = {}

@description('IPv4 address for the www A record (documentation range by default).')
param wwwIpv4 string = '203.0.113.10'

var zoneName = 'lagb-a11.net'

resource zone 'Microsoft.Network/dnsZones@2018-05-01' = {
  name: zoneName
  location: 'global'
  tags: tags
}

resource www 'Microsoft.Network/dnsZones/A@2018-05-01' = {
  parent: zone
  name: 'www'
  properties: {
    TTL: 3600
    ARecords: [
      {
        ipv4Address: wwwIpv4
      }
    ]
  }
}

resource mail 'Microsoft.Network/dnsZones/MX@2018-05-01' = {
  parent: zone
  name: 'mail'
  properties: {
    TTL: 3600
    MXRecords: [
      {
        exchange: 'mail.lagb-a11.net'
        preference: 10
      }
    ]
  }
}

resource verifyTxt 'Microsoft.Network/dnsZones/TXT@2018-05-01' = {
  parent: zone
  name: '@'
  properties: {
    TTL: 3600
    TXTRecords: [
      {
        value: [
          'lagb-a11-verification=lab'
        ]
      }
    ]
  }
}

output location string = location
output zoneName string = zone.name
output wwwIpv4 string = wwwIpv4
