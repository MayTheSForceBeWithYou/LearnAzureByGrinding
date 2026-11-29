targetScope = 'resourceGroup'

@description('Azure region for the storage account.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a08-storage-data-services'
  exercise: 'a08-e01-file-share-soft-delete'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'lagb${uniqueString(resourceGroup().id, 'e01')}'
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  tags: tags
  properties: {
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false
    accessTier: 'Hot'
  }
}

output location string = location
output tags object = tags

// ---- Your resources go below this line. ----
resource fileServices 'Microsoft.Storage/storageAccounts/fileServices@2023-05-01' = {
  parent: storage
  name: 'default'
  properties: {
    // shareDeleteRetentionPolicy: https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/fileservices
    shareDeleteRetentionPolicy: {
      enabled: true
      days: 7
    }
  }
}

resource share 'Microsoft.Storage/storageAccounts/fileServices/shares@2023-05-01' = {
  parent: fileServices
  name: 'lab'
  properties: {
    // shareQuota / accessTier: https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/fileservices/shares
    shareQuota: 1
    accessTier: 'TransactionOptimized'
  }
}
