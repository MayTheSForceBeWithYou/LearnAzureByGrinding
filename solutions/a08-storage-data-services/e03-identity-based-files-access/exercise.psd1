@{
    Tags            = @('WRITE')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.Storage/storageAccounts'
        'Microsoft.Storage/storageAccounts/fileServices'
        'Microsoft.Storage/storageAccounts/fileServices/shares'
        'Microsoft.Authorization/roleAssignments'
    )
}
