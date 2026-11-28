targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a09-virtual-networks'
  exercise: 'a09-e04-route-table-udr'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

output location string = location
output tags object = tags

// ---- Your resources go below this line. ----
// disableBgpRoutePropagation true = portal "Propagate gateway routes" Disabled.
// https://learn.microsoft.com/azure/virtual-network/manage-route-table
// Route: addressPrefix, nextHopType VirtualAppliance, nextHopIpAddress (private only).
// https://learn.microsoft.com/azure/templates/microsoft.network/2024-05-01/routetables
// Appliance NIC also needs Azure IP forwarding (not set here; no VM in this file).
// https://learn.microsoft.com/azure/virtual-network/virtual-networks-udr-overview
resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-app'
  location: location
  tags: tags
  properties: {}
}

resource routeTable 'Microsoft.Network/routeTables@2024-05-01' = {
  name: 'lagb-rt-app'
  location: location
  tags: tags
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        name: 'default-to-nva'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopType: 'VirtualAppliance'
          nextHopIpAddress: '10.0.0.4'
        }
      }
    ]
  }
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
        name: 'appliance'
        properties: {
          addressPrefix: '10.0.0.0/24'
          networkSecurityGroup: {
            id: nsg.id
          }
        }
      }
      {
        name: 'app'
        properties: {
          addressPrefix: '10.0.1.0/24'
          networkSecurityGroup: {
            id: nsg.id
          }
          routeTable: {
            id: routeTable.id
          }
        }
      }
    ]
  }
}
