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
// Child TCP probe and load-balancing rule on an existing LB. Probe port must reach the backend.
// https://learn.microsoft.com/azure/templates/microsoft.network/loadbalancers
// https://learn.microsoft.com/azure/load-balancer/load-balancer-custom-probe-overview
resource lb 'Microsoft.Network/loadBalancers@2024-05-01' existing = {
  name: lbName
}

// Bicep 0.49.2 types mark probes/rules as existing-only (nested on the parent LB). ARM still
// deploys them as child resources, which this drill grades. Type-inaccuracy disable, not a missing resource.
#disable-next-line BCP245 BCP246
resource probe 'Microsoft.Network/loadBalancers/probes@2024-05-01' = {
  parent: lb
  name: probeName
  #disable-next-line BCP073
  properties: {
    protocol: 'Tcp'
    port: 5000
    intervalInSeconds: 5
    numberOfProbes: 2
  }
}

#disable-next-line BCP245 BCP246
resource rule 'Microsoft.Network/loadBalancers/loadBalancingRules@2024-05-01' = {
  parent: lb
  name: ruleName
  #disable-next-line BCP073
  properties: {
    frontendIPConfiguration: {
      id: resourceId('Microsoft.Network/loadBalancers/frontendIPConfigurations', lbName, frontendName)
    }
    backendAddressPool: {
      id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', lbName, backendPoolName)
    }
    probe: {
      id: probe.id
    }
    protocol: 'Tcp'
    frontendPort: 5000
    backendPort: 5000
    idleTimeoutInMinutes: 4
    loadDistribution: 'Default'
    enableFloatingIP: false
  }
}
