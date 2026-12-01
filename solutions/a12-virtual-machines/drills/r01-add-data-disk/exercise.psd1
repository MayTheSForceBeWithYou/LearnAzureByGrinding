@{
    Tags            = @('DRILL')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'whole-file'
    ExpectResources = @(
        'Microsoft.Compute/disks'
    )
}
