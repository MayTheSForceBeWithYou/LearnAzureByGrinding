targetScope = 'resourceGroup'

@description('Azure region for the lab. lab-up overlays .lab-env.json location; do not hard-code a region here.')
param location string = resourceGroup().location

@description('Course tags from lab-up (New-LabTags).')
param tags object = {}

@description('Linux runtime stack.')
param linuxFxVersion string = 'NODE|24-lts'

@description('Custom hostname to bind. Empty means default azurewebsites.net host only. Live path: az104-lab.skopekreep.com.')
param customHostName string = ''

@description('When true, map customHostName as a hostname binding without TLS. DNS CNAME and asuid TXT must already exist at the student DNS host.')
param deployCustomDomain bool = false

@description('When true with deployCustomDomain, emit the App Service managed certificate and SNI binding. Requires the hostname to already be mapped.')
param deployManagedCertificate bool = false

var planName = 'asp-a14e06-${uniqueString(resourceGroup().id)}'
var appName = 'app-a14e06-${uniqueString(resourceGroup().id)}'
var mapHost = deployCustomDomain && !empty(customHostName)
var bindSsl = mapHost && deployManagedCertificate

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

resource managedCert 'Microsoft.Web/certificates@2024-04-01' = if (bindSsl) {
  name: customHostName
  location: location
  tags: tags
  properties: {
    serverFarmId: plan.id
    canonicalName: customHostName
  }
}

resource hostBind 'Microsoft.Web/sites/hostNameBindings@2024-04-01' = if (mapHost) {
  parent: app
  name: customHostName
  properties: union({
    siteName: app.name
    hostNameType: 'Verified'
  }, bindSsl ? {
    sslState: 'SniEnabled'
    thumbprint: managedCert!.properties.thumbprint
  } : {})
}

output location string = location
output planName string = plan.name
output appName string = app.name
output defaultHostName string = app.properties.defaultHostName
output customDomainVerificationId string = app.properties.customDomainVerificationId
output customHostName string = customHostName
output deployCustomDomain bool = deployCustomDomain
output deployManagedCertificate bool = deployManagedCertificate
output linuxFxVersion string = linuxFxVersion
