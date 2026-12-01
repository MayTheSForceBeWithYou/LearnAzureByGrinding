@{
    Tags             = @('MODIFY')
    Entry            = 'main.bicep'
    Test             = 'main.tests.ps1'
    StudentRegion    = 'whole-file'
    ExpectResources  = @(
        'Microsoft.Compute/virtualMachines'
        'Microsoft.Compute/disks'
    )
    ExpectProperties = @(
        @{ ResourceType = 'Microsoft.Compute/virtualMachines'; Path = 'properties.hardwareProfile.vmSize'; Value = 'Standard_B2s' }
        @{ ResourceType = 'Microsoft.Compute/disks'; Path = 'sku.name'; Value = 'StandardSSD_LRS' }
        @{ ResourceType = 'Microsoft.Compute/disks'; Path = 'properties.diskSizeGB'; Value = 128 }
    )
}
