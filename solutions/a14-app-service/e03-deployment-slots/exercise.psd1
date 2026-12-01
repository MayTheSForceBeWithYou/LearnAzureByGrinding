@{
    Tags            = @('WRITE', 'LAB')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.Web/serverfarms'
        'Microsoft.Web/sites'
        'Microsoft.Web/sites/slots'
        'Microsoft.Web/sites/config'
    )
}
