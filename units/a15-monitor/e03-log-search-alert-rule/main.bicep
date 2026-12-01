targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a15-monitor'
  exercise: 'a15-e03-log-search-alert-rule'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

resource logs 'Microsoft.OperationalInsights/workspaces@2022-10-01' = {
  name: 'lagb-a15e03-logs'
  location: location
  tags: tags
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

resource logAlert 'Microsoft.Insights/scheduledQueryRules@2023-12-01' = {
  name: 'alert-a15e03-blob'
  location: location
  tags: tags
  kind: 'LogAlert'
  properties: {
    displayName: 'alert-a15e03-blob'
    description: 'Starter query uses AzureDiagnostics. Change the table, frequency, window, and severity.'
    severity: 4
    enabled: true
    evaluationFrequency: 'PT1H'
    windowSize: 'PT1H'
    skipQueryValidation: true
    scopes: [
      logs.id
    ]
    criteria: {
      allOf: [
        {
          query: 'AzureDiagnostics | where Category == "StorageRead"'
          timeAggregation: 'Count'
          operator: 'GreaterThan'
          threshold: 0
          failingPeriods: {
            numberOfEvaluationPeriods: 1
            minFailingPeriodsToAlert: 1
          }
        }
      ]
    }
  }
}

output location string = location
output tags object = tags
