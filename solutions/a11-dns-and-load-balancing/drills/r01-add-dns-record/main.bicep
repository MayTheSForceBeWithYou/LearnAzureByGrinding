targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a11-dns-and-load-balancing'
  exercise: 'a11-r01-add-dns-record'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Existing public DNS zone that receives the new record.')
param zoneName string = 'lagb-a11.net'

@description('Name of the TXT record to add (relative to the zone).')
param recordName string = 'verify'

@description('TTL in seconds.')
param ttl int = 3600

output location string = location
output tags object = tags
output zoneName string = zoneName
output recordName string = recordName
output ttl int = ttl

// ---- Your resources go below this line. ----
// Child TXT (or SRV) on an existing public zone. TTL is on the record set.
// https://learn.microsoft.com/azure/dns/dns-zones-records
resource zone 'Microsoft.Network/dnsZones@2018-05-01' existing = {
  name: zoneName
}

resource txt 'Microsoft.Network/dnsZones/TXT@2018-05-01' = {
  parent: zone
  name: recordName
  properties: {
    TTL: 3600
    TXTRecords: [
      {
        value: [
          'lagb-a11-verify'
        ]
      }
    ]
  }
}
