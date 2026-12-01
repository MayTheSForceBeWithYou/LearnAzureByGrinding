targetScope = 'resourceGroup'

@description('Azure region for the lab. lab-up overlays .lab-env.json location; do not hard-code a region here.')
param location string = resourceGroup().location

@description('Course tags from lab-up (New-LabTags).')
param tags object = {}

@description('When true, deploy a Linux Standard_B2s_v2 VM and enable Azure Disk Encryption (OS + data).')
param deployEncryptedVm bool = false

@description('SSH public key for the encrypted VM. Required at deploy time when deployEncryptedVm is true. Never commit a real key.')
@secure()
param sshPublicKey string = ''

@description('Admin username for the encrypted VM.')
param adminUsername string = 'azureuser'

var vnetName = 'vnet-a12e07-app'
var nsgSubnetName = 'lagb-nsg-e07-subnet'
var nsgNicName = 'lagb-nsg-e07-nic'
var vmName = 'vm-a12e07-linux'
var nicName = 'nic-a12e07'
var diskName = 'disk-a12e07-data'
var workloadSubnetName = 'workload'
var kvName = 'kva12e07${uniqueString(resourceGroup().id)}'
var logsWorkspaceName = 'lagb-a12e07-logs'

// Format LUN 0 and write /etc/fstab before ADE. Linux ADE requires data disks listed in
// fstab with UUID + nofail (Learn disk-encryption-overview Additional VM requirements).
// Empty attached disks have no filesystem until partitioned (Learn attach-disk-portal).
// /dev/disk/azure/scsi1/lun0 is the Azure Linux agent LUN symlink (Learn troubleshoot-device-names-problems).
var formatLun0Command = 'bash -lc "set -eux; DISK=/dev/disk/azure/scsi1/lun0; PART=/dev/disk/azure/scsi1/lun0-part1; i=0; while [ ! -e $DISK ] && [ $i -lt 30 ]; do sleep 2; i=$((i+1)); done; test -e $DISK; if [ ! -e $PART ]; then parted $DISK --script mklabel gpt mkpart primary ext4 0% 100%; partprobe $DISK; j=0; while [ ! -e $PART ] && [ $j -lt 15 ]; do sleep 2; j=$((j+1)); done; fi; test -e $PART; blkid -s TYPE -o value $PART | grep -q . || mkfs.ext4 -F $PART; mkdir -p /data0; UUID=$(blkid -s UUID -o value $PART); grep -q $UUID /etc/fstab || echo UUID=$UUID /data0 ext4 defaults,nofail 0 0 >> /etc/fstab; mount -a; lsblk"'

resource logs 'Microsoft.OperationalInsights/workspaces@2022-10-01' = {
  name: logsWorkspaceName
  location: location
  tags: tags
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

resource kv 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: kvName
  location: location
  tags: tags
  properties: {
    sku: {
      family: 'A'
      name: 'standard'
    }
    tenantId: tenant().tenantId
    enableRbacAuthorization: true
    enablePurgeProtection: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 90
    enabledForDiskEncryption: true
  }
}

resource kvLogs 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'audit'
  scope: kv
  properties: {
    workspaceId: logs.id
    logs: [
      {
        category: 'AuditEvent'
        enabled: true
      }
    ]
  }
}

resource nsgSubnet 'Microsoft.Network/networkSecurityGroups@2024-05-01' = if (deployEncryptedVm) {
  name: nsgSubnetName
  location: location
  tags: tags
  properties: {}
}

resource nsgNic 'Microsoft.Network/networkSecurityGroups@2024-05-01' = if (deployEncryptedVm) {
  name: nsgNicName
  location: location
  tags: tags
  properties: {}
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = if (deployEncryptedVm) {
  name: vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.17.0.0/16'
      ]
    }
    subnets: [
      {
        name: workloadSubnetName
        properties: {
          addressPrefix: '10.17.0.0/24'
          networkSecurityGroup: {
            id: nsgSubnet!.id
          }
        }
      }
    ]
  }
}

resource nic 'Microsoft.Network/networkInterfaces@2024-05-01' = if (deployEncryptedVm) {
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

resource dataDisk 'Microsoft.Compute/disks@2023-10-02' = if (deployEncryptedVm) {
  name: diskName
  location: location
  tags: tags
  sku: {
    name: 'Standard_LRS'
  }
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskSizeGB: 32
  }
}

resource vm 'Microsoft.Compute/virtualMachines@2024-03-01' = if (deployEncryptedVm) {
  name: vmName
  location: location
  tags: tags
  properties: {
    hardwareProfile: {
      vmSize: 'Standard_B2s_v2'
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
      dataDisks: [
        {
          lun: 0
          createOption: 'Attach'
          managedDisk: {
            id: dataDisk!.id
          }
        }
      ]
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

resource formatLun0 'Microsoft.Compute/virtualMachines/extensions@2024-03-01' = if (deployEncryptedVm) {
  parent: vm
  name: 'format-lun0'
  location: location
  tags: tags
  properties: {
    publisher: 'Microsoft.Azure.Extensions'
    type: 'CustomScript'
    typeHandlerVersion: '2.1'
    autoUpgradeMinorVersion: true
    settings: {
      commandToExecute: formatLun0Command
    }
  }
}

resource ade 'Microsoft.Compute/virtualMachines/extensions@2024-03-01' = if (deployEncryptedVm) {
  parent: vm
  name: 'AzureDiskEncryptionForLinux'
  location: location
  tags: tags
  dependsOn: [
    formatLun0
  ]
  properties: {
    publisher: 'Microsoft.Azure.Security'
    type: 'AzureDiskEncryptionForLinux'
    typeHandlerVersion: '1.2'
    autoUpgradeMinorVersion: true
    settings: {
      EncryptionOperation: 'EnableEncryption'
      KeyVaultURL: kv.properties.vaultUri
      KeyVaultResourceId: kv.id
      VolumeType: 'All'
      ResizeOSDisk: false
    }
  }
}

resource shutdown 'Microsoft.DevTestLab/schedules@2018-09-15' = if (deployEncryptedVm) {
  name: 'shutdown-computevm-${vmName}'
  location: location
  tags: tags
  properties: {
    status: 'Enabled'
    taskType: 'ComputeVmShutdownTask'
    dailyRecurrence: {
      time: '1900'
    }
    timeZoneId: 'Pacific Standard Time'
    targetResourceId: vm!.id
    notificationSettings: {
      status: 'Disabled'
    }
  }
}

output location string = location
output deployEncryptedVm bool = deployEncryptedVm
output kvName string = kv.name
