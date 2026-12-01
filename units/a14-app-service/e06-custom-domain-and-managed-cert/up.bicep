targetScope = 'resourceGroup'

@description('Azure region for the lab. lab-up overlays .lab-env.json location; do not hard-code a region here.')
param location string = resourceGroup().location

@description('Course tags from lab-up (New-LabTags).')
param tags object = {}

@description('Linux runtime stack.')
param linuxFxVersion string = 'NODE|24-lts'

@description('Custom hostname to bind. Empty means default azurewebsites.net host only. Live path: az104-lab.skopekreep.com.')
param customHostName string = ''

@description('When true, emit hostNameBinding and App Service managed certificate for customHostName. DNS CNAME and asuid TXT stay at the student DNS host.')
param deployCustomDomain bool = false

var planName = 'asp-a14e06-${uniqueString(resourceGroup().id)}'
var appName = 'app-a14e06-${uniqueString(resourceGroup().id)}'
var bindCustom = deployCustomDomain && !empty(customHostName)

resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: planName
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
  name: appName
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

resource managedCert 'Microsoft.Web/certificates@2024-04-01' = if (bindCustom) {
  name: customHostName
  location: location
  tags: tags
  properties: {
    serverFarmId: plan.id
    canonicalName: customHostName
  }
}

resource hostBind 'Microsoft.Web/sites/hostNameBindings@2024-04-01' = if (bindCustom) {
  parent: app
  name: customHostName
  properties: {
    sslState: 'SniEnabled'
    thumbprint: managedCert!.properties.thumbprint
  }
}

output location string = location
output planName string = plan.name
output appName string = app.name
output customHostName string = customHostName
output deployCustomDomain bool = deployCustomDomain
output linuxFxVersion string = linuxFxVersion
