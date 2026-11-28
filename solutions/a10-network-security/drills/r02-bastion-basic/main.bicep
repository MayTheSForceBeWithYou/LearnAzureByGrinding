targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a10-network-security'
  exercise: 'a10-r02-bastion-basic'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Existing virtual network that receives AzureBastionSubnet.')
param vnetName string = 'lagb-vnet'

@description('IPv4 prefix for AzureBastionSubnet (/26 or larger).')
param bastionSubnetPrefix string = '10.0.1.0/26'

@description('Resource id of an existing Standard static public IP (this drill does not create a public IP).')
param publicIpId string = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/lagb/providers/Microsoft.Network/publicIPAddresses/lagb-pip'

@description('Name of the Bastion host.')
param bastionName string = 'lagb-bastion'

output location string = location
output tags object = tags
output vnetName string = vnetName
output bastionSubnetPrefix string = bastionSubnetPrefix
output publicIpId string = publicIpId
output bastionName string = bastionName

// ---- Your resources go below this line. ----
// sku.name Basic; ipConfigurations[].properties.publicIPAddress.id and subnet.id.
// https://learn.microsoft.com/azure/templates/microsoft.network/2024-05-01/bastionhosts
// AzureBastionSubnet must be /26 or larger; Basic needs a Standard static PIP (given as publicIpId).
// https://learn.microsoft.com/azure/bastion/configuration-settings
resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' existing = {
  name: vnetName
}

resource bastionSubnet 'Microsoft.Network/virtualNetworks/subnets@2024-05-01' = {
  parent: vnet
  name: 'AzureBastionSubnet'
  properties: {
    addressPrefix: bastionSubnetPrefix
  }
}

resource bastion 'Microsoft.Network/bastionHosts@2024-05-01' = {
  name: bastionName
  location: location
  tags: tags
  sku: {
    name: 'Basic'
  }
  properties: {
    ipConfigurations: [
      {
        name: 'IpConf'
        properties: {
          subnet: {
            id: bastionSubnet.id
          }
          publicIPAddress: {
            id: publicIpId
          }
        }
      }
    ]
  }
}
