targetScope = 'resourceGroup'

@description('Neighbour only. Record the VM move in ANSWER.md. Do not change this file.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a12-virtual-machines'
  exercise: 'a12-e06-move-vm-resource-group'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('SSH public key for the Linux VM. Passed at deploy time; never stored in a file in this repo.')
@secure()
param sshPublicKey string = ''

@description('Admin username for the Linux VM.')
param adminUsername string = 'azureuser'

@description('Neighbour only. Record the resource-group move in ANSWER.md. Do not change this file.')
param sourceResourceGroup string = 'rg-a12e06-source'

@description('Empty resource group that receives the moved VM in the constructed scenario.')
param targetResourceGroup string = 'rg-a12e06-target'

output location string = location
output tags object = tags
output adminUsername string = adminUsername
output sourceResourceGroup string = sourceResourceGroup
output targetResourceGroup string = targetResourceGroup

resource nsgSubnet 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-e06-subnet'
  location: location
  tags: tags
  properties: {}
}

resource nsgNic 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-e06-nic'
  location: location
  tags: tags
  properties: {}
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-a12e06-app'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.16.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'workload'
        properties: {
          addressPrefix: '10.16.0.0/24'
          networkSecurityGroup: {
            id: nsgSubnet.id
          }
        }
      }
    ]
  }
}

resource nic 'Microsoft.Network/networkInterfaces@2024-05-01' = {
  name: 'nic-a12e06'
  location: location
  tags: tags
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '${vnet.id}/subnets/workload'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: nsgNic.id
    }
  }
}

resource vm 'Microsoft.Compute/virtualMachines@2024-03-01' = {
  name: 'vm-a12e06-linux'
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B1s'
    }
    osProfile: {
      computerName: 'vm-a12e06-linux'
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
          id: nic.id
        }
      ]
    }
  }
}

resource shutdown 'Microsoft.DevTestLab/schedules@2018-09-15' = {
  name: 'shutdown-computevm-${vm.name}'
  location: location
  tags: tags
  properties: {
    status: 'Enabled'
    taskType: 'ComputeVmShutdownTask'
    dailyRecurrence: {
      time: '1900'
    }
    timeZoneId: 'Pacific Standard Time'
    targetResourceId: vm.id
    notificationSettings: {
      status: 'Disabled'
    }
  }
}
