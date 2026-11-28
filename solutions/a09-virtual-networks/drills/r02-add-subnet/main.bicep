targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a09-virtual-networks'
  exercise: 'a09-r02-add-subnet'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Existing virtual network that receives the new subnet.')
param vnetName string = 'lagb-vnet'

@description('Existing empty NSG to associate with the new subnet.')
param nsgName string = 'lagb-nsg'

@description('Name of the subnet to add.')
param subnetName string = 'lagb-app'

@description('IPv4 prefix for the new subnet.')
param subnetPrefix string = '10.0.2.0/24'

output location string = location
output tags object = tags
output vnetName string = vnetName
output nsgName string = nsgName
output subnetName string = subnetName
output subnetPrefix string = subnetPrefix

// ---- Your resources go below this line. ----
// Child Microsoft.Network/virtualNetworks/subnets only (never also inline on the VNet).
// parent: https://learn.microsoft.com/azure/azure-resource-manager/bicep/child-resource-name-type
resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' existing = {
  name: vnetName
}

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' existing = {
  name: nsgName
}

resource subnet 'Microsoft.Network/virtualNetworks/subnets@2024-05-01' = {
  parent: vnet
  name: subnetName
  properties: {
    addressPrefix: subnetPrefix
    networkSecurityGroup: {
      id: nsg.id
    }
  }
}
