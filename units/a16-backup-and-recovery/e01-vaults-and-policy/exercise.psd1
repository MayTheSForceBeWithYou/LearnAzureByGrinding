@{
    Tags            = @('WRITE')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.RecoveryServices/vaults'
        'Microsoft.DataProtection/backupVaults'
        'Microsoft.RecoveryServices/vaults/backupPolicies'
    )
}
