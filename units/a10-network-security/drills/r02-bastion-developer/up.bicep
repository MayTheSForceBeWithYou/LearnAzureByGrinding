targetScope = 'resourceGroup'

@description('Azure region for the lab. Course labs use East US; Developer SKU is not listed there.')
param location string = resourceGroup().location

@description('Course tags from lab-up (New-LabTags).')
param tags object = {}

@description('Bastion SKU. Developer needs no AzureBastionSubnet and no public IP. Default Basic because Developer is not in East US.')
@allowed([
  'Developer'
  'Basic'
  'Standard'
])
param bastionSku string = 'Basic'

@description('When true, deploy a Linux Standard_B1s VM with no public IP for Bastion connection tests.')
param deployTestVm bool = false

@description('SSH public key for the test VM. Required at deploy time when deployTestVm is true. Never commit a real key.')
@secure()
param sshPublicKey string = ''

@description('Admin username for the test VM.')
param adminUsername string = 'azureuser'

var dedicatedBastion = bastionSku != 'Developer'
var vnetName = 'lagb-vnet-bastion'
var nsgSubnetName = 'lagb-nsg-subnet'
var nsgNicName = 'lagb-nsg-nic'
var pipName = 'lagb-pip-bastion'
var bastionName = 'lagb-bastion'
var vmName = 'lagb-vm-test'
var nicName = 'lagb-nic-test'
var workloadSubnetName = 'workload'
var bastionSubnetName = 'AzureBastionSubnet'

resource nsgSubnet 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: nsgSubnetName
  location: location
  tags: tags
  properties: {}
}

resource nsgNic 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: nsgNicName
  location: location
  tags: tags
  properties: {}
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.60.0.0/16'
      ]
    }
    subnets: dedicatedBastion ? [
      {
        name: workloadSubnetName
        properties: {
          addressPrefix: '10.60.0.0/24'
          networkSecurityGroup: {
            id: nsgSubnet.id
          }
        }
      }
      {
        name: bastionSubnetName
        properties: {
          addressPrefix: '10.60.1.0/26'
        }
      }
    ] : [
      {
        name: workloadSubnetName
        properties: {
          addressPrefix: '10.60.0.0/24'
          networkSecurityGroup: {
            id: nsgSubnet.id
          }
        }
      }
    ]
  }
}

resource pip 'Microsoft.Network/publicIPAddresses@2024-05-01' = if (dedicatedBastion) {
  name: pipName
  location: location
  tags: tags
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
    publicIPAddressVersion: 'IPv4'
  }
}

resource bastion 'Microsoft.Network/bastionHosts@2024-05-01' = {
  name: bastionName
  location: location
  tags: tags
  sku: {
    name: bastionSku
  }
  properties: dedicatedBastion ? {
    ipConfigurations: [
      {
        name: 'ip-configuration'
        properties: {
          publicIPAddress: {
            id: pip!.id
          }
          subnet: {
            id: '${vnet.id}/subnets/${bastionSubnetName}'
          }
        }
      }
    ]
  } : {
    virtualNetwork: {
      id: vnet.id
    }
  }
}

resource nic 'Microsoft.Network/networkInterfaces@2024-05-01' = if (deployTestVm) {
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
            id: '${vnet.id}/subnets/${workloadSubnetName}'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: nsgNic.id
    }
  }
}

resource vm 'Microsoft.Compute/virtualMachines@2024-03-01' = if (deployTestVm) {
  name: vmName
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B1s'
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

resource shutdown 'Microsoft.DevTestLab/schedules@2018-09-15' = if (deployTestVm) {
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
output bastionSku string = bastionSku
output deployTestVm bool = deployTestVm
