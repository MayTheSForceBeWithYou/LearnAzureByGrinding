targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a14-app-service'
  exercise: 'a14-r02-plan-scale-out-capacity'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Name of the given S1 App Service plan.')
param planName string = 'asp-a14r02-web'

output location string = location
output tags object = tags
output planName string = planName

// ---- Your resources go below this line. ----
resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: planName
  location: location
  tags: tags
  kind: 'linux'
  sku: {
    name: 'S1'
    tier: 'Standard'
    capacity: 3
  }
  properties: {
    reserved: true
  }
}
