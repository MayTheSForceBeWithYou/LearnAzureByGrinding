targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a11-dns-and-load-balancing'
  exercise: 'a11-r02-lb-rule-and-probe'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Existing load balancer that receives the probe and rule.')
param lbName string = 'lbi-a11e03-app'

@description('Existing frontend IP configuration name on that load balancer.')
param frontendName string = 'fe-internal'

@description('Existing backend pool name on that load balancer.')
param backendPoolName string = 'bepool-app'

@description('Name of the new TCP probe.')
param probeName string = 'probe-5000'

@description('Name of the new load-balancing rule.')
param ruleName string = 'rule-5000'

output location string = location
output tags object = tags
output lbName string = lbName
output frontendName string = frontendName
output backendPoolName string = backendPoolName
output probeName string = probeName
output ruleName string = ruleName

// ---- Your resources go below this line. ----
// Nested probes and loadBalancingRules on one loadBalancers resource. The child types
// Microsoft.Network/loadBalancers/probes and .../loadBalancingRules are read-only.
// https://learn.microsoft.com/azure/templates/microsoft.network/loadbalancers/probes
// https://learn.microsoft.com/azure/templates/microsoft.network/loadbalancers
resource lb 'Microsoft.Network/loadBalancers@2024-05-01' = {
  name: lbName
  location: location
  tags: tags
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  properties: {
    frontendIPConfigurations: [
      {
        name: frontendName
        properties: {
          privateIPAddress: '10.11.1.10'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-a11e03-app', 'app')
          }
        }
      }
    ]
    backendAddressPools: [
      {
        name: backendPoolName
      }
    ]
    probes: [
      {
        name: probeName
        properties: {
          protocol: 'Tcp'
          port: 5000
          intervalInSeconds: 5
          numberOfProbes: 2
        }
      }
    ]
    loadBalancingRules: [
      {
        name: ruleName
        properties: {
          frontendIPConfiguration: {
            id: resourceId('Microsoft.Network/loadBalancers/frontendIPConfigurations', lbName, frontendName)
          }
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', lbName, backendPoolName)
          }
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', lbName, probeName)
          }
          protocol: 'Tcp'
          frontendPort: 5000
          backendPort: 5000
          idleTimeoutInMinutes: 4
          loadDistribution: 'Default'
          enableFloatingIP: false
        }
      }
    ]
  }
}
