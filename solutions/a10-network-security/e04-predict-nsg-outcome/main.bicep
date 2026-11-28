targetScope = 'resourceGroup'

@description('Neighbour only. Predict NSG verdicts into ANSWER.md. Do not change this file.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a10-network-security'
  exercise: 'a10-e04-predict-nsg-outcome'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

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

resource nsgSubnet 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-subnet'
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
    ]
  }
}

resource nsgNic 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-nic'
  location: location
  tags: tags
  properties: {
    securityRules: [
      {
        name: 'allow-sql-web-to-db'
        properties: {
          priority: 200
          direction: 'Outbound'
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
            id: nsgSubnet.id
          }
        }
      }
    ]
  }
}
