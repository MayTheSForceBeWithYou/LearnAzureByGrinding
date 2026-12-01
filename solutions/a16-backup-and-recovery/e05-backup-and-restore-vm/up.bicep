targetScope = 'resourceGroup'

@description('Azure region for the lab. lab-up overlays .lab-env.json location; do not hard-code a region here.')
param location string = resourceGroup().location

@description('Course tags from lab-up (New-LabTags).')
param tags object = {}

@description('When true, deploy a Linux Standard_B1s VM with no public IP so you can enable backup on a cheap resource.')
param deployProtectedVm bool = false

@description('SSH public key for the protected VM. Required at deploy time when deployProtectedVm is true. Never commit a real key.')
@secure()
param sshPublicKey string = ''

@description('Admin username for the protected VM.')
param adminUsername string = 'azureuser'

var vaultName = 'rsv${uniqueString(resourceGroup().id, 'a16e05')}'
var policyName = 'pol-a16e05-vm'
var vnetName = 'lagb-vnet-bak'
var nsgSubnetName = 'lagb-nsg-subnet'
var nsgNicName = 'lagb-nsg-nic'
var vmName = 'lagb-vm-bak'
var nicName = 'lagb-nic-bak'
var workloadSubnetName = 'workload'

resource vault 'Microsoft.RecoveryServices/vaults@2024-04-01' = {
  name: vaultName
  location: location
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

resource policy 'Microsoft.RecoveryServices/vaults/backupPolicies@2024-04-01' = {
  parent: vault
  name: policyName
  properties: {
    backupManagementType: 'AzureIaasVM'
    policyType: 'V1'
    instantRpRetentionRangeInDays: 2
    timeZone: 'UTC'
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2025-01-01T02:00:00Z'
      ]
    }
    retentionPolicy: {
      retentionPolicyType: 'LongTermRetentionPolicy'
      dailySchedule: {
        retentionTimes: [
          '2025-01-01T02:00:00Z'
        ]
        retentionDuration: {
          count: 30
          durationType: 'Days'
        }
      }
    }
  }
}

resource nsgSubnet 'Microsoft.Network/networkSecurityGroups@2024-05-01' = if (deployProtectedVm) {
  name: nsgSubnetName
  location: location
  tags: tags
  properties: {}
}

resource nsgNic 'Microsoft.Network/networkSecurityGroups@2024-05-01' = if (deployProtectedVm) {
  name: nsgNicName
  location: location
  tags: tags
  properties: {}
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = if (deployProtectedVm) {
  name: vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.61.0.0/16'
      ]
    }
    subnets: [
      {
        name: workloadSubnetName
        properties: {
          addressPrefix: '10.61.0.0/24'
          networkSecurityGroup: {
            id: nsgSubnet!.id
          }
        }
      }
    ]
  }
}

resource nic 'Microsoft.Network/networkInterfaces@2024-05-01' = if (deployProtectedVm) {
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

resource vm 'Microsoft.Compute/virtualMachines@2024-03-01' = if (deployProtectedVm) {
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

resource shutdown 'Microsoft.DevTestLab/schedules@2018-09-15' = if (deployProtectedVm) {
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
output vaultName string = vault.name
output policyName string = policyName
output deployProtectedVm bool = deployProtectedVm
output vmName string = vmName
