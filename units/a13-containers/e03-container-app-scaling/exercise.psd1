@{
    Tags             = @('MODIFY', 'LAB')
    Entry            = 'main.bicep'
    Test             = 'main.tests.ps1'
    StudentRegion    = 'whole-file'
    ExpectResources  = @(
        'Microsoft.App/managedEnvironments'
        'Microsoft.App/containerApps'
    )
    ExpectProperties = @(
        @{ ResourceType = 'Microsoft.App/containerApps'; Path = 'properties.template.scale.minReplicas'; Value = 0 }
        @{ ResourceType = 'Microsoft.App/containerApps'; Path = 'properties.template.scale.maxReplicas'; Value = 5 }
        @{ ResourceType = 'Microsoft.App/containerApps'; Path = 'properties.template.scale.rules[0].http.metadata.concurrentRequests'; Value = '50' }
    )
}
