targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a10-network-security'
  exercise: 'a10-e01-nsg-with-asgs'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

output location string = location
output tags object = tags

// ---- Your resources go below this line. ----
// destinationApplicationSecurityGroups / sourceApplicationSecurityGroups.
// https://learn.microsoft.com/azure/templates/microsoft.network/2024-05-01/networksecuritygroups
// ASGs used as source and destination in one rule must be in the same VNet.
// https://learn.microsoft.com/azure/virtual-network/application-security-groups
resource asgWeb 'Microsoft.Network/applicationSecurityGroups@2024-05-01' = {
  name: 'lagb-asg-web'
  location: location
  tags: tags
}

resource asgDb 'Microsoft.Network/applicationSecurityGroups@2024-05-01' = {
  name: 'lagb-asg-db'
  location: location
  tags: tags
}

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-app'
  location: location
  tags: tags
  properties: {
    securityRules: [
      {
        name: 'allow-https-to-web'
        properties: {
          priority: 200
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '443'
          sourceAddressPrefix: 'VirtualNetwork'
          destinationApplicationSecurityGroups: [
            {
              id: asgWeb.id
            }
          ]
        }
      }
      {
        name: 'allow-sql-web-to-db'
        properties: {
          priority: 210
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '1433'
          sourceApplicationSecurityGroups: [
            {
              id: asgWeb.id
            }
          ]
          destinationApplicationSecurityGroups: [
            {
              id: asgDb.id
            }
          ]
        }
      }
    ]
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'lagb-vnet-app'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.40.0.0/16'
      ]
    }
    subnets: [
      {
        name: 'app'
        properties: {
          addressPrefix: '10.40.1.0/24'
          networkSecurityGroup: {
            id: nsg.id
          }
        }
      }
    ]
  }
}
