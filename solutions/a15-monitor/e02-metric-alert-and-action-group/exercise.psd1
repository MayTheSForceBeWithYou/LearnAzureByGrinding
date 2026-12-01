@{
    Tags            = @('WRITE')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.Storage/storageAccounts'
        'Microsoft.Insights/actionGroups'
        'Microsoft.Insights/metricAlerts'
    )
}
