targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a09-virtual-networks'
  exercise: 'a09-e01-vnet-with-subnets'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

output location string = location
output tags object = tags

// ---- Your resources go below this line. ----
// This exercise grades inline properties.subnets (not child subnet resources).
// ARM incremental mode, verbatim: "For subnets, specify the values through the `subnets` property
// on the Microsoft.Network/virtualNetworks resource."
// https://learn.microsoft.com/azure/azure-resource-manager/templates/deployment-modes
// Bicep VNet scenarios recommend the opposite (child subnets); do not blend the two quotes.
// https://learn.microsoft.com/azure/azure-resource-manager/bicep/scenarios-virtual-networks
// Template: https://learn.microsoft.com/azure/templates/microsoft.network/2024-05-01/virtualnetworks
resource nsgApp 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-app'
  location: location
  tags: tags
  properties: {}
}

resource nsgData 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-data'
  location: location
  tags: tags
  properties: {}
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'lagb-vnet'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'app'
        properties: {
          addressPrefix: '10.0.0.0/24'
          networkSecurityGroup: {
            id: nsgApp.id
          }
        }
      }
      {
        name: 'data'
        properties: {
          addressPrefix: '10.0.1.0/24'
          networkSecurityGroup: {
            id: nsgData.id
          }
        }
      }
    ]
  }
}
