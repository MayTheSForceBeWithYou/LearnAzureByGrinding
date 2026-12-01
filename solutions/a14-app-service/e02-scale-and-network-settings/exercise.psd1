@{
    Tags             = @('MODIFY')
    Entry            = 'main.bicep'
    Test             = 'main.tests.ps1'
    StudentRegion    = 'whole-file'
    ExpectResources  = @(
        'Microsoft.Web/serverfarms'
        'Microsoft.Web/sites'
    )
    ExpectProperties = @(
        @{ ResourceType = 'Microsoft.Web/serverfarms'; Path = 'sku.name'; Value = 'S1' }
        @{ ResourceType = 'Microsoft.Web/serverfarms'; Path = 'sku.capacity'; Value = 2 }
    )
}
