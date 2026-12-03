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

@description('Backup vault region in this constructed scenario (same region as the source VM). A Recovery Services vault that protects a VM must be in the VM region.')
param backupVaultLocation string = 'eastus'

@description('Site Recovery vault region in this constructed scenario (must not be the source VM region).')
param siteRecoveryVaultLocation string = 'westus2'

resource backupVault 'Microsoft.RecoveryServices/vaults@2024-04-01' = {
  name: 'rsv-a16e04-backup'
  location: backupVaultLocation
  tags: tags
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
}

resource siteRecoveryVault 'Microsoft.RecoveryServices/vaults@2024-04-01' = {
  name: 'rsv-a16e04-asr'
  location: siteRecoveryVaultLocation
  tags: tags
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
}

resource policy 'Microsoft.RecoveryServices/vaults/backupPolicies@2024-04-01' = {
  parent: backupVault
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
output backupVaultLocation string = backupVaultLocation
output siteRecoveryVaultLocation string = siteRecoveryVaultLocation
output tags object = tags
