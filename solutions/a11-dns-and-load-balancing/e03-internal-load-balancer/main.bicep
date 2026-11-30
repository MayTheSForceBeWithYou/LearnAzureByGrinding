targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a11-dns-and-load-balancing'
  exercise: 'a11-e03-internal-load-balancer'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

output location string = location
output tags object = tags

// ---- Your resources go below this line. ----
// Standard SKU; internal frontend is a private IP on a subnet (no public IP).
// Components: frontend, backend pool, probe, rule.
// https://learn.microsoft.com/azure/load-balancer/load-balancer-overview
// https://learn.microsoft.com/azure/load-balancer/components
// Template: https://learn.microsoft.com/azure/templates/microsoft.network/loadbalancers
// Inside this resource, point the rule at frontend/pool/probe with resourceId (BCP079).
resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'lagb-nsg-app'
  location: location
  tags: tags
  properties: {}
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-a11e03-app'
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
          addressPrefix: '10.11.1.0/24'
          networkSecurityGroup: {
            id: nsg.id
          }
        }
      }
    ]
  }
}

resource appSubnet 'Microsoft.Network/virtualNetworks/subnets@2024-05-01' existing = {
  parent: vnet
  name: 'app'
}

resource lb 'Microsoft.Network/loadBalancers@2024-05-01' = {
  name: 'lbi-a11e03-app'
  location: location
  tags: tags
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  properties: {
    frontendIPConfigurations: [
      {
        name: 'fe-internal'
        properties: {
          privateIPAddress: '10.11.1.10'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: appSubnet.id
          }
        }
      }
    ]
    backendAddressPools: [
      {
        name: 'bepool-app'
      }
    ]
    probes: [
      {
        name: 'probe-8080'
        properties: {
          protocol: 'Tcp'
          port: 8080
          intervalInSeconds: 5
          numberOfProbes: 2
        }
      }
    ]
    loadBalancingRules: [
      {
        name: 'rule-8080'
        properties: {
          frontendIPConfiguration: {
            id: resourceId('Microsoft.Network/loadBalancers/frontendIPConfigurations', 'lbi-a11e03-app', 'fe-internal')
          }
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lbi-a11e03-app', 'bepool-app')
          }
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', 'lbi-a11e03-app', 'probe-8080')
          }
          protocol: 'Tcp'
          frontendPort: 8080
          backendPort: 8080
          idleTimeoutInMinutes: 4
          loadDistribution: 'Default'
          enableFloatingIP: false
        }
      }
    ]
  }
}
