targetScope = 'resourceGroup'

@description('Azure region for the lab storage account.')
param location string = resourceGroup().location

@description('Public IPv4 address allowed through the storage firewall (your client IP).')
param allowedIp string = '203.0.113.10'

@description('Course tags from lab-up (New-LabTags). Default expiry is 8 hours.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a07-storage-access'
  exercise: 'a07-e04-create-and-use-sas'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

// `allowSharedKeyAccess` is true only in this lab `up.bicep`. Nathan's Option A
// (SPEC 4.5) keeps `Azure.Storage.LocalAuth` on and suppresses it only for this
// file (units and solutions copies); see `ps-rule.yaml` and
// `.ps-rule/A07-e04-localauth.Rule.yaml`. Every other storage account in this
// batch keeps `allowSharedKeyAccess: false`.
resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'lagb${uniqueString(resourceGroup().id, 'e04lab')}'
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
    allowSharedKeyAccess: true
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
      ipRules: [
        {
          value: allowedIp
          action: 'Allow'
        }
      ]
    }
  }
}

resource blobServices 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storage
  name: 'default'
}

resource labContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: blobServices
  name: 'lab'
}

output location string = location
output tags object = tags
output allowedIp string = allowedIp
output storageAccountName string = storage.name
output containerName string = labContainer.name
