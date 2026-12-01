@{
    Tags             = @('DRILL')
    Entry            = 'main.bicep'
    Test             = 'main.tests.ps1'
    StudentRegion    = 'below-marker'
    ExpectResources  = @(
        'Microsoft.RecoveryServices/vaults'
        'Microsoft.RecoveryServices/vaults/backupconfig'
    )
    ExpectProperties = @(
        @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupconfig'; Path = 'properties.softDeleteFeatureState'; Value = 'Enabled' }
        @{ ResourceType = 'Microsoft.RecoveryServices/vaults/backupconfig'; Path = 'properties.softDeleteRetentionPeriodInDays'; Value = 14 }
    )
}
