targetScope = 'resourceGroup'

@description('Azure region for the storage account.')
param location string = resourceGroup().location

@description('Blob prefix the delete rule matches.')
param prefixMatch string = 'scratch/'

@description('Delete current blobs under the prefix after this many days.')
param deleteAfterDays int = 7

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a08-storage-data-services'
  exercise: 'a08-r02-lifecycle-delete-rule'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'lagb${uniqueString(resourceGroup().id, 'r02')}'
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
  }
}

output location string = location
output prefixMatch string = prefixMatch
output deleteAfterDays int = deleteAfterDays
output tags object = tags

// ---- Your resources go below this line. ----
resource policy 'Microsoft.Storage/storageAccounts/managementPolicies@2023-05-01' = {
  parent: storage
  name: 'default'
  properties: {
    // https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/managementpolicies
    policy: {
      rules: [
        {
          enabled: true
          name: 'scratch-delete'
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
                delete: {
                  daysAfterModificationGreaterThan: deleteAfterDays
                }
              }
            }
          }
        }
      ]
    }
  }
}
