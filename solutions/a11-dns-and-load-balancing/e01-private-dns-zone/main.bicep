targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a11-dns-and-load-balancing'
  exercise: 'a11-e01-private-dns-zone'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

output location string = location
output tags object = tags

// ---- Your resources go below this line. ----
// Private DNS zone location is the literal 'global' (tests grade the compiled string).
// https://learn.microsoft.com/azure/templates/microsoft.network/privatednszones
// VNet link + registrationEnabled: https://learn.microsoft.com/azure/dns/private-dns-virtual-network-links
resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-corp'
  location: location
  tags: tags
  properties: {}
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-a11e01-corp'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.11.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'app'
        properties: {
          addressPrefix: '10.11.0.0/24'
          networkSecurityGroup: {
            id: nsg.id
          }
        }
      }
    ]
  }
}

resource zone 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  name: 'corp.lagb.internal'
  location: 'global'
  tags: tags
}

resource vnetLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: zone
  name: 'link-corp'
  location: 'global'
  tags: tags
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vnet.id
    }
  }
}

resource app01 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: zone
  name: 'app01'
  properties: {
    ttl: 3600
    aRecords: [
      {
        ipv4Address: '10.11.0.4'
      }
    ]
  }
}

resource db01 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: zone
  name: 'db01'
  properties: {
    ttl: 3600
    aRecords: [
      {
        ipv4Address: '10.11.0.5'
      }
    ]
  }
}

resource web 'Microsoft.Network/privateDnsZones/CNAME@2024-06-01' = {
  parent: zone
  name: 'web'
  properties: {
    ttl: 3600
    cnameRecord: {
      cname: 'app01.corp.lagb.internal'
    }
  }
}
