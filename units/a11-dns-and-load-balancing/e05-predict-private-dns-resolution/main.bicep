targetScope = 'resourceGroup'

@description('Neighbour only. Predict private DNS resolution into ANSWER.md. Do not change this file.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a11-dns-and-load-balancing'
  exercise: 'a11-e05-predict-private-dns-resolution'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

resource nsgHub 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-hub'
  location: location
  tags: tags
  properties: {}
}

resource nsgApp 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-app'
  location: location
  tags: tags
  properties: {}
}

resource nsgOps 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-ops'
  location: location
  tags: tags
  properties: {}
}

resource vnetHub 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-a11e05-hub'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.50.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'hub'
        properties: {
          addressPrefix: '10.50.0.0/24'
          networkSecurityGroup: {
            id: nsgHub.id
          }
        }
      }
    ]
  }
}

resource vnetApp 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-a11e05-app'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.51.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'app'
        properties: {
          addressPrefix: '10.51.1.0/24'
          networkSecurityGroup: {
            id: nsgApp.id
          }
        }
      }
    ]
  }
}

resource vnetOps 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-a11e05-ops'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.52.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'ops'
        properties: {
          addressPrefix: '10.52.0.0/24'
          networkSecurityGroup: {
            id: nsgOps.id
          }
        }
      }
    ]
  }
}

resource hubToApp 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-05-01' = {
  parent: vnetHub
  name: 'hub-to-app'
  properties: {
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
    remoteVirtualNetwork: {
      id: vnetApp.id
    }
  }
}

resource appToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-05-01' = {
  parent: vnetApp
  name: 'app-to-hub'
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

resource zoneSvc 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  name: 'svc.lagb.internal'
  location: 'global'
  tags: tags
}

resource zoneData 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  name: 'data.lagb.internal'
  location: 'global'
  tags: tags
}

resource linkSvcHub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: zoneSvc
  name: 'link-hub'
  location: 'global'
  properties: {
    registrationEnabled: true
    virtualNetwork: {
      id: vnetHub.id
    }
  }
}

resource linkSvcApp 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: zoneSvc
  name: 'link-app'
  location: 'global'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vnetApp.id
    }
  }
}

resource linkDataApp 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: zoneData
  name: 'link-app'
  location: 'global'
  properties: {
    registrationEnabled: true
    virtualNetwork: {
      id: vnetApp.id
    }
  }
}

resource api01 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: zoneSvc
  name: 'api01'
  properties: {
    ttl: 3600
    aRecords: [
      {
        ipv4Address: '10.51.1.4'
      }
    ]
  }
}

resource sql01 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: zoneData
  name: 'sql01'
  properties: {
    ttl: 3600
    aRecords: [
      {
        ipv4Address: '10.51.2.4'
      }
    ]
  }
}
