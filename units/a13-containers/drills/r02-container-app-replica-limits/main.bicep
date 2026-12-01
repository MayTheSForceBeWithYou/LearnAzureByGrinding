targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a13-containers'
  exercise: 'a13-r02-container-app-replica-limits'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Name of the Container App to declare.')
param appName string = 'ca-a13r02-drill'

@description('Container image for the app.')
param image string = 'mcr.microsoft.com/k8se/quickstart:latest'

resource environment 'Microsoft.App/managedEnvironments@2024-03-01' = {
  name: 'cae-a13r02-drill'
  location: location
  tags: tags
  properties: {
    appLogsConfiguration: {
      destination: 'none'
    }
    workloadProfiles: [
      {
        name: 'Consumption'
        workloadProfileType: 'Consumption'
      }
    ]
  }
}

output location string = location
output tags object = tags
output appName string = appName
output image string = image
output environmentId string = environment.id

// ---- Your resources go below this line. ----
