targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a16-backup-and-recovery'
  exercise: 'a16-r02-vault-soft-delete-setting'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Name of the Recovery Services vault to declare.')
param vaultName string = 'rsv-a16r02-vault'

output location string = location
output tags object = tags
output vaultName string = vaultName

// ---- Your resources go below this line. ----
