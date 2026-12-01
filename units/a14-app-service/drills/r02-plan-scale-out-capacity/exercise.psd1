@{
    Tags            = @('DRILL')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.Web/serverfarms'
    )
    ExpectProperties = @(
        @{ ResourceType = 'Microsoft.Web/serverfarms'; Path = 'sku.name'; Value = 'S1' }
        @{ ResourceType = 'Microsoft.Web/serverfarms'; Path = 'sku.capacity'; Value = 3 }
    )
}
