targetScope = 'resourceGroup'

@description('Source-region location for the optional VM. lab-up overlays .lab-env.json location; do not hard-code a region here.')
param location string = resourceGroup().location

@description('Vault and target region. Must not equal the source VM region for Azure-to-Azure Site Recovery. lab-up does not overlay this parameter.')
param targetLocation string = 'westus2'

@description('Course tags from lab-up (New-LabTags).')
param tags object = {}

@description('When true, deploy a Linux Standard_B2s VM in the source region (ASR needs at least two active vCPUs).')
param deploySourceVm bool = false

@description('SSH public key for the source VM. Required at deploy time when deploySourceVm is true. Never commit a real key.')
@secure()
param sshPublicKey string = ''

@description('Admin username for the source VM.')
param adminUsername string = 'azureuser'

var vaultName = 'rsv${uniqueString(resourceGroup().id, 'a16e06')}'
var vnetName = 'lagb-vnet-asr'
var nsgSubnetName = 'lagb-nsg-subnet'
var nsgNicName = 'lagb-nsg-nic'
var vmName = 'lagb-vm-asr'
var nicName = 'lagb-nic-asr'
var workloadSubnetName = 'workload'

resource vault 'Microsoft.RecoveryServices/vaults@2024-04-01' = {
  name: vaultName
  location: targetLocation
  tags: tags
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
}

resource vaultStorage 'Microsoft.RecoveryServices/vaults/backupstorageconfig@2024-04-01' = {
  parent: vault
  name: 'vaultstorageconfig'
  properties: {
    storageModelType: 'LocallyRedundant'
    storageType: 'LocallyRedundant'
    storageTypeState: 'Unlocked'
  }
}

resource vaultConfig 'Microsoft.RecoveryServices/vaults/backupconfig@2024-04-01' = {
  parent: vault
  name: 'vaultconfig'
  properties: {
    enhancedSecurityState: 'Enabled'
    softDeleteFeatureState: 'Enabled'
    softDeleteRetentionPeriodInDays: 14
  }
}

resource nsgSubnet 'Microsoft.Network/networkSecurityGroups@2024-05-01' = if (deploySourceVm) {
  name: nsgSubnetName
  location: location
  tags: tags
  properties: {}
}

resource nsgNic 'Microsoft.Network/networkSecurityGroups@2024-05-01' = if (deploySourceVm) {
  name: nsgNicName
  location: location
  tags: tags
  properties: {}
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = if (deploySourceVm) {
  name: vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.62.0.0/16'
      ]
    }
    subnets: [
      {
        name: workloadSubnetName
        properties: {
          addressPrefix: '10.62.0.0/24'
          networkSecurityGroup: {
            id: nsgSubnet!.id
          }
        }
      }
    ]
  }
}

resource nic 'Microsoft.Network/networkInterfaces@2024-05-01' = if (deploySourceVm) {
  name: nicName
  location: location
  tags: tags
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '${vnet!.id}/subnets/${workloadSubnetName}'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: nsgNic!.id
    }
  }
}

resource vm 'Microsoft.Compute/virtualMachines@2024-03-01' = if (deploySourceVm) {
  name: vmName
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B2s'
    }
    osProfile: {
      computerName: vmName
      adminUsername: adminUsername
      linuxConfiguration: {
        disablePasswordAuthentication: true
        ssh: {
          publicKeys: [
            {
              path: '/home/${adminUsername}/.ssh/authorized_keys'
              keyData: sshPublicKey
            }
          ]
        }
      }
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: '0001-com-ubuntu-server-jammy'
        sku: '22_04-lts-gen2'
        version: 'latest'
      }
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic!.id
        }
      ]
    }
  }
}

resource shutdown 'Microsoft.DevTestLab/schedules@2018-09-15' = if (deploySourceVm) {
  name: 'shutdown-computevm-${vmName}'
  location: location
  tags: tags
  properties: {
    status: 'Enabled'
    taskType: 'ComputeVmShutdownTask'
    dailyRecurrence: {
      time: '1900'
    }
    timeZoneId: 'Eastern Standard Time'
    targetResourceId: vm!.id
    notificationSettings: {
      status: 'Disabled'
    }
  }
}

output location string = location
output targetLocation string = targetLocation
output vaultName string = vault.name
output deploySourceVm bool = deploySourceVm
output vmName string = vmName
