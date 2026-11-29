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
