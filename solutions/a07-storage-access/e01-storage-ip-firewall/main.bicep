targetScope = 'resourceGroup'

@description('Azure region for the storage account.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a07-storage-access'
  exercise: 'a07-e01-storage-ip-firewall'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('IPv4 addresses or CIDR ranges allowed through the storage firewall.')
param allowedIps array = [
  '203.0.113.10'
]

output location string = location
output tags object = tags
output allowedIps array = allowedIps

// ---- Your resources go below this line. ----
resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'lagb${uniqueString(resourceGroup().id, 'e01')}'
  location: location
  tags: tags
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false
    // networkAcls / ipRules: https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
      ipRules: [for ip in allowedIps: {
        value: ip
        action: 'Allow'
      }]
    }
  }
}
