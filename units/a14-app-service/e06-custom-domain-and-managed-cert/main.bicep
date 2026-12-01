targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a14-app-service'
  exercise: 'a14-e06-custom-domain-and-managed-cert'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Linux runtime stack.')
param linuxFxVersion string = 'NODE|24-lts'

@description('Custom hostname to bind. Empty means default azurewebsites.net host only. Live path: az104-lab.skopekreep.com.')
param customHostName string = ''

output location string = location
output tags object = tags
output linuxFxVersion string = linuxFxVersion
output customHostName string = customHostName

// ---- Your resources go below this line. ----
