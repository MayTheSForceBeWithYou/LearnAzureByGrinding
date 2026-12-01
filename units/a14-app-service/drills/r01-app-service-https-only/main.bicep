targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a14-app-service'
  exercise: 'a14-r01-app-service-https-only'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Name of the given App Service plan.')
param planName string = 'asp-a14r01-web'

@description('Name of the given web app.')
param appName string = 'app-a14r01-web'

@description('Linux runtime stack.')
param linuxFxVersion string = 'NODE|24-lts'

output location string = location
output tags object = tags
output planName string = planName
output appName string = appName
output linuxFxVersion string = linuxFxVersion

// ---- Your resources go below this line. ----
