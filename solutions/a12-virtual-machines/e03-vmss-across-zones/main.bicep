targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a12-virtual-machines'
  exercise: 'a12-e03-vmss-across-zones'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Admin username for the Linux VM. Pair with a @secure() sshPublicKey parameter at deploy time; never store a key in this file.')
param adminUsername string = 'azureuser'

output location string = location
output tags object = tags
output adminUsername string = adminUsername

// ---- Your resources go below this line. ----
@description('SSH public key for the Linux VM. Passed at deploy time; never stored in a file in this repo.')
@secure()
param sshPublicKey string = ''

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-e03'
  location: location
  tags: tags
  properties: {}
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-a12e03-app'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.13.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'app'
        properties: {
          addressPrefix: '10.13.0.0/24'
          networkSecurityGroup: {
            id: nsg.id
          }
        }
      }
    ]
  }
}

resource vmss 'Microsoft.Compute/virtualMachineScaleSets@2024-03-01' = {
  name: 'vmss-a12e03-app'
  location: location
  tags: tags
  zones: [
    '1'
    '2'
  ]
  sku: {
    name: 'Standard_B1s'
    tier: 'Standard'
    capacity: 2
  }
  properties: {
    orchestrationMode: 'Flexible'
    platformFaultDomainCount: 1
    singlePlacementGroup: false
    virtualMachineProfile: {
      osProfile: {
        computerNamePrefix: 'vmss03'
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
        networkApiVersion: '2022-11-01'
        networkInterfaceConfigurations: [
          {
            name: 'nic-config'
            properties: {
              primary: true
              enableIPForwarding: false
              networkSecurityGroup: {
                id: nsg.id
              }
              ipConfigurations: [
                {
                  name: 'ipconfig1'
                  properties: {
                    subnet: {
                      id: '${vnet.id}/subnets/app'
                    }
                  }
                }
              ]
            }
          }
        ]
      }
    }
  }
}
