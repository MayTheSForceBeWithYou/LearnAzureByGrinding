targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a10-network-security'
  exercise: 'a10-r01-nsg-deny-rule'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Existing NSG that receives the deny rule.')
param nsgName string = 'lagb-nsg'

@description('Priority for the new inbound deny (100-4096).')
param rulePriority int = 400

@description('Name of the deny rule.')
param ruleName string = 'deny-inbound-internet-ssh'

output location string = location
output tags object = tags
output nsgName string = nsgName
output rulePriority int = rulePriority
output ruleName string = ruleName

// ---- Your resources go below this line. ----
// Child securityRules: direction, access, priority, protocol, port/prefix ranges.
// https://learn.microsoft.com/azure/templates/microsoft.network/2024-05-01/networksecuritygroups/securityrules
resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' existing = {
  name: nsgName
}

resource denySsh 'Microsoft.Network/networkSecurityGroups/securityRules@2024-05-01' = {
  parent: nsg
  name: ruleName
  properties: {
    priority: rulePriority
    direction: 'Inbound'
    access: 'Deny'
    protocol: 'Tcp'
    sourcePortRange: '*'
    destinationPortRange: '22'
    sourceAddressPrefix: 'Internet'
    destinationAddressPrefix: '*'
  }
}
