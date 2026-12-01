targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a14-app-service'
  exercise: 'a14-e01-plan-and-web-app'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Linux runtime stack. Learn F1 Linux sample uses node|24-lts; az webapp list-runtimes --os linux lists current values.')
param linuxFxVersion string = 'NODE|24-lts'

output location string = location
output tags object = tags
output linuxFxVersion string = linuxFxVersion

// ---- Your resources go below this line. ----
