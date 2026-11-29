targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a09-virtual-networks'
  exercise: 'a09-e02-two-way-peering'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

output location string = location
output tags object = tags

// ---- Your resources go below this line. ----
// Peering properties: allowVirtualNetworkAccess, allowForwardedTraffic, allowGatewayTransit, useRemoteGateways,
// remoteVirtualNetwork.id. Template:
// https://learn.microsoft.com/azure/templates/microsoft.network/2024-05-01/virtualnetworks/virtualnetworkpeerings
// Both directions required; address spaces must not overlap. A first side stays Initiated until the second exists.
// https://learn.microsoft.com/azure/virtual-network/virtual-network-manage-peering
resource nsgHub 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-hub'
  location: location
  tags: tags
  properties: {}
}

resource nsgSpoke 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-spoke'
  location: location
  tags: tags
  properties: {}
}

resource vnetHub 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'lagb-vnet-hub'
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
        name: 'hub-workload'
        properties: {
          addressPrefix: '10.0.0.0/24'
          networkSecurityGroup: {
            id: nsgHub.id
          }
        }
      }
    ]
  }
}

resource vnetSpoke 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'lagb-vnet-spoke'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.1.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'spoke-workload'
        properties: {
          addressPrefix: '10.1.0.0/24'
          networkSecurityGroup: {
            id: nsgSpoke.id
          }
        }
      }
    ]
  }
}

resource hubToSpoke 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-05-01' = {
  parent: vnetHub
  name: 'hub-to-spoke'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
    remoteVirtualNetwork: {
      id: vnetSpoke.id
    }
  }
}

resource spokeToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-05-01' = {
  parent: vnetSpoke
  name: 'spoke-to-hub'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
    remoteVirtualNetwork: {
      id: vnetHub.id
    }
  }
}
