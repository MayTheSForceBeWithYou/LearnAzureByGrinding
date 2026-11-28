targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a09-virtual-networks'
  exercise: 'a09-r01-standard-public-ip'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

output location string = location
output tags object = tags

// ---- Your resources go below this line. ----
// sku.name Standard, publicIPAllocationMethod Static, publicIPAddressVersion IPv4.
// Learn: "On September 30, 2025, Basic SKU public IPs were retired." Standard allocation is static.
// https://learn.microsoft.com/azure/virtual-network/ip-services/public-ip-basic-upgrade-guidance
// Template: https://learn.microsoft.com/azure/templates/microsoft.network/2024-05-01/publicipaddresses
resource pip 'Microsoft.Network/publicIPAddresses@2024-05-01' = {
  name: 'lagb-pip'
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
