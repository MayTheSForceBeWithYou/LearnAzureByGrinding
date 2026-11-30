targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a11-dns-and-load-balancing'
  exercise: 'a11-e02-public-dns-zone-records'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

output location string = location
output tags object = tags

// ---- Your resources go below this line. ----
// Public zone location is the literal 'global'. Record types A / MX / TXT; TTL is on the record set.
// https://learn.microsoft.com/azure/dns/dns-zones-records
// You do not have to own the domain to create the zone (no registrar delegation in this lab).
resource zone 'Microsoft.Network/dnsZones@2018-05-01' = {
  name: 'lagb-a11.net'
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
        ipv4Address: '203.0.113.10'
      }
    ]
  }
}

resource mailA 'Microsoft.Network/dnsZones/A@2018-05-01' = {
  parent: zone
  name: 'mail'
  properties: {
    TTL: 3600
    ARecords: [
      {
        ipv4Address: '203.0.113.11'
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
