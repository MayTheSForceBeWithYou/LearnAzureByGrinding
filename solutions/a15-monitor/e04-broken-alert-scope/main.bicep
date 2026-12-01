targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a15-monitor'
  exercise: 'a15-e04-broken-alert-scope'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

resource logs 'Microsoft.OperationalInsights/workspaces@2022-10-01' = {
  name: 'lagb-a15e04-logs'
  location: location
  tags: tags
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'lagba15e04${uniqueString(resourceGroup().id)}'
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

resource metricAlert 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'alert-a15e04-tx'
  location: 'global'
  tags: tags
  properties: {
    description: 'Transactions on the storage account. Starter scopes the rule at the workspace.'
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
  }
}

output location string = location
output tags object = tags
