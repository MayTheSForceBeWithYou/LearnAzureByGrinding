targetScope = 'resourceGroup'

@description('Azure region for the storage account.')
param location string = resourceGroup().location

@description('Blob prefix the lifecycle rule matches.')
param prefixMatch string = 'logs/'

@description('Delete previous blob versions after this many days.')
param versionDeleteDays int = 14

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a08-storage-data-services'
  exercise: 'a08-e02-blob-lifecycle-rule'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'lagb${uniqueString(resourceGroup().id, 'e02')}'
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
output prefixMatch string = prefixMatch
output versionDeleteDays int = versionDeleteDays

// ---- Your resources go below this line. ----
resource blobs 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storage
  name: 'default'
  properties: {
    isVersioningEnabled: true
  }
}

resource policy 'Microsoft.Storage/storageAccounts/managementPolicies@2023-05-01' = {
  parent: storage
  name: 'default'
  properties: {
    // ManagementPolicyRule / version.delete.daysAfterCreationGreaterThan:
    // https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/managementpolicies
    policy: {
      rules: [
        {
          enabled: true
          name: 'logs-cool-archive-delete'
          type: 'Lifecycle'
          definition: {
            filters: {
              blobTypes: [
                'blockBlob'
              ]
              prefixMatch: [
                prefixMatch
              ]
            }
            actions: {
              baseBlob: {
                tierToCool: {
                  daysAfterModificationGreaterThan: 30
                }
                tierToArchive: {
                  daysAfterModificationGreaterThan: 90
                }
                delete: {
                  daysAfterModificationGreaterThan: 365
                }
              }
              version: {
                delete: {
                  daysAfterCreationGreaterThan: versionDeleteDays
                }
              }
            }
          }
        }
      ]
    }
  }
}
