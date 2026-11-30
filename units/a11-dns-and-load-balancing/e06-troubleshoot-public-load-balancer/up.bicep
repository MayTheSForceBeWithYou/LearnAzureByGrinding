targetScope = 'resourceGroup'

@description('Azure region for the lab. lab-up overlays .lab-env.json location; do not hard-code a region here.')
param location string = resourceGroup().location

@description('Course tags from lab-up (New-LabTags).')
param tags object = {}

@description('When true, deploy two Linux Standard_B1s VMs with no public IP as load-balancer backends.')
param deployBackendVm bool = false

@description('SSH public key for the backend VMs. Required at deploy time when deployBackendVm is true. Never commit a real key.')
@secure()
param sshPublicKey string = ''

@description('Admin username for the backend VMs.')
param adminUsername string = 'azureuser'

var vnetName = 'vnet-a11e06-app'
var nsgSubnetName = 'lagb-nsg-subnet'
var nsgNicName = 'lagb-nsg-nic'
var pipName = 'pip-a11e06'
var lbName = 'lbe-a11e06-app'
var poolName = 'bepool-app'
var probeName = 'probe-http'
var ruleName = 'rule-http'
var frontendName = 'fe-public'
var vm1Name = 'lagb-vm-be1'
var vm2Name = 'lagb-vm-be2'
var nic1Name = 'lagb-nic-be1'
var nic2Name = 'lagb-nic-be2'
var workloadSubnetName = 'app'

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
        '10.16.0.0/16'
      ]
    }
    subnets: [
      {
        name: workloadSubnetName
        properties: {
          addressPrefix: '10.16.1.0/24'
          networkSecurityGroup: {
            id: nsgSubnet.id
          }
        }
      }
    ]
  }
}

resource pip 'Microsoft.Network/publicIPAddresses@2024-05-01' = {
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

resource lb 'Microsoft.Network/loadBalancers@2024-05-01' = {
  name: lbName
  location: location
  tags: tags
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  properties: {
    frontendIPConfigurations: [
      {
        name: frontendName
        properties: {
          publicIPAddress: {
            id: pip.id
          }
        }
      }
    ]
    backendAddressPools: [
      {
        name: poolName
      }
    ]
    probes: [
      {
        name: probeName
        properties: {
          protocol: 'Http'
          port: 80
          requestPath: '/healthz'
          intervalInSeconds: 5
          numberOfProbes: 2
        }
      }
    ]
    loadBalancingRules: [
      {
        name: ruleName
        properties: {
          frontendIPConfiguration: {
            id: resourceId('Microsoft.Network/loadBalancers/frontendIPConfigurations', lbName, frontendName)
          }
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', lbName, poolName)
          }
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', lbName, probeName)
          }
          protocol: 'Tcp'
          frontendPort: 80
          backendPort: 80
          idleTimeoutInMinutes: 4
          loadDistribution: 'Default'
          enableFloatingIP: false
        }
      }
    ]
  }
}

resource nic1 'Microsoft.Network/networkInterfaces@2024-05-01' = if (deployBackendVm) {
  name: nic1Name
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
          loadBalancerBackendAddressPools: [
            {
              id: '${lb.id}/backendAddressPools/${poolName}'
            }
          ]
        }
      }
    ]
    networkSecurityGroup: {
      id: nsgNic.id
    }
  }
}

resource nic2 'Microsoft.Network/networkInterfaces@2024-05-01' = if (deployBackendVm) {
  name: nic2Name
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
          loadBalancerBackendAddressPools: [
            {
              id: '${lb.id}/backendAddressPools/${poolName}'
            }
          ]
        }
      }
    ]
    networkSecurityGroup: {
      id: nsgNic.id
    }
  }
}

resource vm1 'Microsoft.Compute/virtualMachines@2024-03-01' = if (deployBackendVm) {
  name: vm1Name
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B1s'
    }
    osProfile: {
      computerName: vm1Name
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
          id: nic1!.id
        }
      ]
    }
  }
}

resource vm2 'Microsoft.Compute/virtualMachines@2024-03-01' = if (deployBackendVm) {
  name: vm2Name
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B1s'
    }
    osProfile: {
      computerName: vm2Name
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
          id: nic2!.id
        }
      ]
    }
  }
}

resource shutdown1 'Microsoft.DevTestLab/schedules@2018-09-15' = if (deployBackendVm) {
  name: 'shutdown-computevm-${vm1Name}'
  location: location
  tags: tags
  properties: {
    status: 'Enabled'
    taskType: 'ComputeVmShutdownTask'
    dailyRecurrence: {
      time: '1900'
    }
    timeZoneId: 'Eastern Standard Time'
    targetResourceId: vm1!.id
    notificationSettings: {
      status: 'Disabled'
    }
  }
}

resource shutdown2 'Microsoft.DevTestLab/schedules@2018-09-15' = if (deployBackendVm) {
  name: 'shutdown-computevm-${vm2Name}'
  location: location
  tags: tags
  properties: {
    status: 'Enabled'
    taskType: 'ComputeVmShutdownTask'
    dailyRecurrence: {
      time: '1900'
    }
    timeZoneId: 'Eastern Standard Time'
    targetResourceId: vm2!.id
    notificationSettings: {
      status: 'Disabled'
    }
  }
}

output location string = location
output lbName string = lb.name
output deployBackendVm bool = deployBackendVm
