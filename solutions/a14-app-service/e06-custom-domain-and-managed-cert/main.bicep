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
resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: 'asp-a14e06-web'
  location: location
  tags: tags
  kind: 'linux'
  sku: {
    name: 'B1'
    tier: 'Basic'
    capacity: 1
  }
  properties: {
    reserved: true
  }
}

resource app 'Microsoft.Web/sites@2024-04-01' = {
  name: 'app-a14e06-web'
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
    }
  }
}

resource managedCert 'Microsoft.Web/certificates@2024-04-01' = if (!empty(customHostName)) {
  name: customHostName
  location: location
  tags: tags
  properties: {
    serverFarmId: plan.id
    canonicalName: customHostName
  }
}

resource hostBind 'Microsoft.Web/sites/hostNameBindings@2024-04-01' = if (!empty(customHostName)) {
  parent: app
  name: customHostName
  properties: {
    sslState: 'SniEnabled'
    thumbprint: managedCert!.properties.thumbprint
  }
}
