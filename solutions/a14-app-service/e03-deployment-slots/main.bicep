targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a14-app-service'
  exercise: 'a14-e03-deployment-slots'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Linux runtime stack.')
param linuxFxVersion string = 'NODE|24-lts'

output location string = location
output tags object = tags
output linuxFxVersion string = linuxFxVersion

// ---- Your resources go below this line. ----
resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: 'asp-a14e03-web'
  location: location
  tags: tags
  kind: 'linux'
  sku: {
    name: 'S1'
    tier: 'Standard'
    capacity: 1
  }
  properties: {
    reserved: true
  }
}

resource app 'Microsoft.Web/sites@2024-04-01' = {
  name: 'app-a14e03-web'
  location: location
  tags: tags
  kind: 'app,linux'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: linuxFxVersion
      minTlsVersion: '1.2'
      ftpsState: 'FtpsOnly'
      appSettings: [
        {
          name: 'SLOT_ROLE'
          value: 'production'
        }
      ]
    }
  }
}

resource stagingSlot 'Microsoft.Web/sites/slots@2024-04-01' = {
  parent: app
  name: 'staging'
  location: location
  tags: tags
  kind: 'app,linux'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: linuxFxVersion
      minTlsVersion: '1.2'
      ftpsState: 'FtpsOnly'
      appSettings: [
        {
          name: 'SLOT_ROLE'
          value: 'staging'
        }
      ]
    }
  }
}

resource slotConfig 'Microsoft.Web/sites/config@2024-04-01' = {
  parent: app
  name: 'slotConfigNames'
  properties: {
    appSettingNames: [
      'SLOT_ROLE'
    ]
  }
}
