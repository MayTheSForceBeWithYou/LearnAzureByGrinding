@{
    Tags             = @('DRILL')
    Entry            = 'main.bicep'
    Test             = 'main.tests.ps1'
    StudentRegion    = 'below-marker'
    ExpectResources  = @(
        'Microsoft.RecoveryServices/vaults/backupPolicies'
    )
    ExpectProperties = @(
        @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.backupManagementType'; Value = 'AzureIaasVM' }
        @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.schedulePolicy.scheduleRunFrequency'; Value = 'Daily' }
        @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupPolicies'; Path = 'properties.retentionPolicy.dailySchedule.retentionDuration.count'; Value = 30 }
    )
}
