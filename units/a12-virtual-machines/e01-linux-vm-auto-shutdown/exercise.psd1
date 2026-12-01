@{
    Tags            = @('WRITE')
    Entry           = 'main.bicep'
    Test            = 'main.tests.ps1'
    StudentRegion   = 'below-marker'
    ExpectResources = @(
        'Microsoft.Compute/virtualMachines'
        'Microsoft.Compute/disks'
        'Microsoft.Network/virtualNetworks'
        'Microsoft.Network/networkInterfaces'
        'Microsoft.DevTestLab/schedules'
    )
}
