targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a13-containers'
  exercise: 'a13-r01-aci-environment-variable'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Name of the container group to declare.')
param groupName string = 'aci-a13r01-drill'

@description('Name of the container instance inside the group.')
param containerName string = 'wordcount'

@description('Container image for the given group.')
param image string = 'mcr.microsoft.com/azuredocs/aci-wordcount:latest'

output location string = location
output tags object = tags
output groupName string = groupName
output containerName string = containerName
output image string = image

// ---- Your resources go below this line. ----
resource group 'Microsoft.ContainerInstance/containerGroups@2023-05-01' = {
  name: groupName
  location: location
  tags: tags
  properties: {
    osType: 'Linux'
    restartPolicy: 'Always'
    containers: [
      {
        name: containerName
        properties: {
          image: image
          environmentVariables: [
            {
              name: 'APP_MODE'
              value: 'drill'
            }
          ]
          resources: {
            requests: {
              cpu: 1
              memoryInGB: 1
            }
          }
        }
      }
    ]
  }
}
