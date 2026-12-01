targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a15-monitor'
  exercise: 'a15-e02-metric-alert-and-action-group'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

output location string = location
output tags object = tags

// ---- Your resources go below this line. ----
resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'lagba15e02${uniqueString(resourceGroup().id)}'
  location: location
  tags: tags
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false
  }
}

resource ag 'Microsoft.Insights/actionGroups@2023-01-01' = {
  name: 'ag-a15e02-email'
  location: 'global'
  tags: tags
  properties: {
    groupShortName: 'a15e02ag'
    enabled: true
    emailReceivers: [
      {
        name: 'ops-email'
        emailAddress: 'a15-alerts@example.com'
        useCommonAlertSchema: true
      }
    ]
  }
}

resource metricAlert 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'alert-a15e02-tx'
  location: 'global'
  tags: tags
  properties: {
    description: 'Storage Transactions Total GreaterThan 10.'
    severity: 3
    enabled: true
    scopes: [
      storage.id
    ]
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allOf: [
        {
          name: 'tx'
          metricName: 'Transactions'
          metricNamespace: 'Microsoft.Storage/storageAccounts'
          timeAggregation: 'Total'
          operator: 'GreaterThan'
          threshold: 10
          criterionType: 'StaticThresholdCriterion'
        }
      ]
    }
    actions: [
      {
        actionGroupId: ag.id
      }
    ]
  }
}
