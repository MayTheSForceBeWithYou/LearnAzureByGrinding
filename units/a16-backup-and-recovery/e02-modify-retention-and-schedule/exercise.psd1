@{
    Tags             = @('MODIFY')
    Entry            = 'main.bicep'
    Test             = 'main.tests.ps1'
    StudentRegion    = 'whole-file'
    ExpectResources  = @(
        'Microsoft.RecoveryServices/vaults'
        'Microsoft.RecoveryServices/vaults/backupPolicies'
    )
    ExpectProperties = @(
        @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.schedulePolicy.scheduleRunTimes[0]'; Value = '2025-01-01T02:00:00Z' }
        @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.retentionPolicy.dailySchedule.retentionTimes[0]'; Value = '2025-01-01T02:00:00Z' }
        @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.retentionPolicy.dailySchedule.retentionDuration.count'; Value = 30 }
    )
}
