targetScope = 'resourceGroup'

@description('Neighbour only. Record CLI and portal backup/restore, reports, and alerts in ANSWER.md. The optional lab is up.bicep.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a16-backup-and-recovery'
  exercise: 'a16-e05-backup-and-restore-vm'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

resource vault 'Microsoft.RecoveryServices/vaults@2024-04-01' = {
  name: 'rsv-a16e05-vault'
  location: location
  tags: tags
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
}

output location string = location
output tags object = tags
