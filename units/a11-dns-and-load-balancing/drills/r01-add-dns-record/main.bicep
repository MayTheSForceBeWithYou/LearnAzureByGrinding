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
