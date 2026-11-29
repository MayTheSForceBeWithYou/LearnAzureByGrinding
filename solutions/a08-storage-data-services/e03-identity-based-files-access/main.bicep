targetScope = 'resourceGroup'

@description('Azure region for the storage account.')
param location string = resourceGroup().location

@description('Object id of the Entra group that receives SMB share access. Fake default; supply a real group id to deploy.')
param groupObjectId string = '00000000-0000-0000-0000-0000000000cc'

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a08-storage-data-services'
  exercise: 'a08-e03-identity-based-files-access'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

output location string = location
output tags object = tags
output groupObjectId string = groupObjectId

// ---- Your resources go below this line. ----
var smbShareContributorRoleId = '0c867c2a-1d8c-454a-a3db-ab2ea1bdc8bb' // https://learn.microsoft.com/azure/role-based-access-control/built-in-roles/storage#storage-file-data-smb-share-contributor

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'lagb${uniqueString(resourceGroup().id, 'e03')}'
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
    // directoryServiceOptions AADKERB; activeDirectoryProperties not required for AADKERB.
    // https://learn.microsoft.com/azure/templates/microsoft.storage/2025-06-01/storageaccounts
    azureFilesIdentityBasedAuthentication: {
      directoryServiceOptions: 'AADKERB'
    }
  }
}

resource fileServices 'Microsoft.Storage/storageAccounts/fileServices@2023-05-01' = {
  parent: storage
  name: 'default'
}

resource share 'Microsoft.Storage/storageAccounts/fileServices/shares@2023-05-01' = {
  parent: fileServices
  name: 'lab'
  properties: {
    shareQuota: 1
    accessTier: 'TransactionOptimized'
  }
}

resource smbRole 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  // groupObjectId is a param (BCP120: do not put a runtime principalId in guid()).
  name: guid(storage.id, groupObjectId, smbShareContributorRoleId)
  scope: storage
  properties: {
    roleDefinitionId: tenantResourceId('Microsoft.Authorization/roleDefinitions', smbShareContributorRoleId)
    principalId: groupObjectId
    principalType: 'Group'
  }
}
