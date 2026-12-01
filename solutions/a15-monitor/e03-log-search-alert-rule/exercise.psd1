@{
    Tags             = @('MODIFY')
    Entry            = 'main.bicep'
    Test             = 'main.tests.ps1'
    StudentRegion    = 'whole-file'
    ExpectResources  = @(
        'Microsoft.OperationalInsights/workspaces'
        'Microsoft.Insights/scheduledQueryRules'
    )
    ExpectProperties = @(
        @{ ResourceType = 'Microsoft.Insights/scheduledQueryRules'; Path = 'properties.severity'; Value = 2 }
        @{ ResourceType = 'Microsoft.Insights/scheduledQueryRules'; Path = 'properties.evaluationFrequency'; Value = 'PT5M' }
        @{ ResourceType = 'Microsoft.Insights/scheduledQueryRules'; Path = 'properties.windowSize'; Value = 'PT15M' }
    )
}
