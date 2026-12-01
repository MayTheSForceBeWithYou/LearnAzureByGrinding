@{
    Tags            = @('WRITE')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.Network/virtualNetworks'
        'Microsoft.Network/networkSecurityGroups'
        'Microsoft.Web/serverfarms'
        'Microsoft.Web/sites'
        'Microsoft.Storage/storageAccounts'
        'Microsoft.Insights/actionGroups'
        'Microsoft.Insights/metricAlerts'
        'Microsoft.Insights/diagnosticSettings'
        'Microsoft.OperationalInsights/workspaces'
        'Microsoft.DataProtection/backupVaults'
        'Microsoft.DataProtection/backupVaults/backupPolicies'
    )
}
