@{
    Tags            = @('WRITE')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.OperationalInsights/workspaces'
        'Microsoft.Storage/storageAccounts'
        'Microsoft.Insights/diagnosticSettings'
    )
}
