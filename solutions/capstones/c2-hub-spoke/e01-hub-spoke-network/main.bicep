targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'c2-hub-spoke'
  exercise: 'c2-e01-hub-spoke-network'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

output location string = location
output tags object = tags

// ---- Your resources go below this line. ----
// Hub-spoke: both-way peering, allowForwardedTraffic on, no gateway flags (no VPN/ER gateway).
// https://learn.microsoft.com/azure/virtual-network/virtual-network-manage-peering
// Private zone location 'global'; one link per VNet.
// https://learn.microsoft.com/azure/dns/private-dns-virtual-network-links
// Bastion is lab-only (up.bicep, deployBastion default false). Not in this file.
resource nsgHub 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'nsg-hub'
  location: location
  tags: tags
  properties: {}
}

resource nsgSpoke1 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'nsg-spoke1'
  location: location
  tags: tags
  properties: {}
}

resource nsgSpoke2 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'nsg-spoke2'
  location: location
  tags: tags
  properties: {}
}

resource vnetHub 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'lagb-c2-hub'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.100.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'workload'
        properties: {
          addressPrefix: '10.100.0.0/24'
          networkSecurityGroup: {
            id: nsgHub.id
          }
        }
      }
    ]
  }
}

resource vnetSpoke1 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'lagb-c2-spoke1'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.101.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'workload'
        properties: {
          addressPrefix: '10.101.0.0/24'
          networkSecurityGroup: {
            id: nsgSpoke1.id
          }
        }
      }
    ]
  }
}

resource vnetSpoke2 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'lagb-c2-spoke2'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.102.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'workload'
        properties: {
          addressPrefix: '10.102.0.0/24'
          networkSecurityGroup: {
            id: nsgSpoke2.id
          }
        }
      }
    ]
  }
}

resource hubToSpoke1 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-05-01' = {
  parent: vnetHub
  name: 'hub-to-spoke1'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
    remoteVirtualNetwork: {
      id: vnetSpoke1.id
    }
  }
}

resource spoke1ToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-05-01' = {
  parent: vnetSpoke1
  name: 'spoke1-to-hub'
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

resource hubToSpoke2 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-05-01' = {
  parent: vnetHub
  name: 'hub-to-spoke2'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
    remoteVirtualNetwork: {
      id: vnetSpoke2.id
    }
  }
}

resource spoke2ToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-05-01' = {
  parent: vnetSpoke2
  name: 'spoke2-to-hub'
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

resource zone 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  name: 'hub.lagb.internal'
  location: 'global'
  tags: tags
}

resource linkHub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: zone
  name: 'link-hub'
  location: 'global'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vnetHub.id
    }
  }
}

resource linkSpoke1 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: zone
  name: 'link-spoke1'
  location: 'global'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vnetSpoke1.id
    }
  }
}

resource linkSpoke2 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: zone
  name: 'link-spoke2'
  location: 'global'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vnetSpoke2.id
    }
  }
}
