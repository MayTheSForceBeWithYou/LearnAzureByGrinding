targetScope = 'resourceGroup'

@description('Azure region for the lab. lab-up overlays .lab-env.json location; do not hard-code a region here.')
param location string = resourceGroup().location

@description('Course tags from lab-up (New-LabTags).')
param tags object = {}

@description('When true, deploy Bastion Basic in the hub (AzureBastionSubnet /26 and a Standard static public IP). Off by default.')
param deployBastion bool = false

var hubName = 'lagb-c2-hub'
var spoke1Name = 'lagb-c2-spoke1'
var spoke2Name = 'lagb-c2-spoke2'
var nsgSpoke1Name = 'nsg-spoke1'
var nsgSpoke2Name = 'nsg-spoke2'
var nsgHubName = 'nsg-hub'
var zoneName = 'hub.lagb.internal'
var pipName = 'lagb-c2-pip-bastion'
var bastionName = 'lagb-c2-bastion'
var workloadSubnetName = 'workload'
var bastionSubnetName = 'AzureBastionSubnet'

var hubSubnets = concat(
  [
    {
      name: workloadSubnetName
      properties: {
        addressPrefix: '10.100.0.0/24'
        networkSecurityGroup: {
          id: nsgHub.id
        }
      }
    }
  ],
  deployBastion ? [
    {
      name: bastionSubnetName
      properties: {
        addressPrefix: '10.100.1.0/26'
      }
    }
  ] : []
)

resource nsgHub 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: nsgHubName
  location: location
  tags: tags
  properties: {}
}

resource nsgSpoke1 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: nsgSpoke1Name
  location: location
  tags: tags
  properties: {}
}

resource nsgSpoke2 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: nsgSpoke2Name
  location: location
  tags: tags
  properties: {}
}

resource vnetHub 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: hubName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.100.0.0/16'
      ]
    }
    subnets: hubSubnets
  }
}

resource vnetSpoke1 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: spoke1Name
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
        name: workloadSubnetName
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
  name: spoke2Name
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
        name: workloadSubnetName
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
  name: zoneName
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

resource pip 'Microsoft.Network/publicIPAddresses@2024-05-01' = if (deployBastion) {
  name: pipName
  location: location
  tags: tags
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
    publicIPAddressVersion: 'IPv4'
  }
}

resource bastion 'Microsoft.Network/bastionHosts@2024-05-01' = if (deployBastion) {
  name: bastionName
  location: location
  tags: tags
  sku: {
    name: 'Basic'
  }
  properties: {
    ipConfigurations: [
      {
        name: 'ip-configuration'
        properties: {
          publicIPAddress: {
            id: pip!.id
          }
          subnet: {
            id: '${vnetHub.id}/subnets/${bastionSubnetName}'
          }
        }
      }
    ]
  }
}

output location string = location
output deployBastion bool = deployBastion
output hubName string = vnetHub.name
