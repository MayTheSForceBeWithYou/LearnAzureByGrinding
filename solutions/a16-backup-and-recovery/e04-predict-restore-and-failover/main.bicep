targetScope = 'resourceGroup'

@description('Neighbour only. Predict restore and Site Recovery failover from the constructed fixtures into ANSWER.md. Do not change this file.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a16-backup-and-recovery'
  exercise: 'a16-e04-predict-restore-and-failover'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Vault region in this constructed scenario (not the source VM region).')
param vaultLocation string = 'westus2'

resource vault 'Microsoft.RecoveryServices/vaults@2024-04-01' = {
  name: 'rsv-a16e04-vault'
  location: vaultLocation
  tags: tags
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
}

resource policy 'Microsoft.RecoveryServices/vaults/backupPolicies@2024-04-01' = {
  parent: vault
  name: 'pol-a16e04-vm'
  properties: {
    backupManagementType: 'AzureIaasVM'
    policyType: 'V1'
    instantRpRetentionRangeInDays: 2
    timeZone: 'UTC'
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2025-01-01T02:00:00Z'
      ]
    }
    retentionPolicy: {
      retentionPolicyType: 'LongTermRetentionPolicy'
      dailySchedule: {
        retentionTimes: [
          '2025-01-01T02:00:00Z'
        ]
        retentionDuration: {
          count: 30
          durationType: 'Days'
        }
      }
    }
  }
}

output location string = location
output vaultLocation string = vaultLocation
output tags object = tags
