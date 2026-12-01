targetScope = 'resourceGroup'

@description('Neighbour only. Explain Azure-to-Azure Site Recovery in ANSWER.md. The optional lab is up.bicep.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a16-backup-and-recovery'
  exercise: 'a16-e06-site-recovery-failover'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Vault/target region in this constructed neighbour (must not be the source VM region for A2A).')
param vaultLocation string = 'westus2'

resource vault 'Microsoft.RecoveryServices/vaults@2024-04-01' = {
  name: 'rsv-a16e06-vault'
  location: vaultLocation
  tags: tags
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
}

output location string = location
output vaultLocation string = vaultLocation
output tags object = tags
