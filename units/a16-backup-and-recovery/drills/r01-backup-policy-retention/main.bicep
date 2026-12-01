targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a16-backup-and-recovery'
  exercise: 'a16-r01-backup-policy-retention'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Name of the given Recovery Services vault.')
param vaultName string = 'rsv-a16r01-vault'

@description('Name of the VM backup policy to declare.')
param policyName string = 'pol-a16r01-vm'

resource vault 'Microsoft.RecoveryServices/vaults@2024-04-01' = {
  name: vaultName
  location: location
  tags: tags
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
}

output location string = location
output tags object = tags
output vaultName string = vaultName
output policyName string = policyName

// ---- Your resources go below this line. ----
