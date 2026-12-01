targetScope = 'resourceGroup'

@description('Neighbour only. Predict which action groups run into ANSWER.md. Do not change this file.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a15-monitor'
  exercise: 'a15-e05-predict-alert-processing'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

resource logs 'Microsoft.OperationalInsights/workspaces@2022-10-01' = {
  name: 'lagb-a15e05-logs'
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
  name: 'lagba15e05logs'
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

resource agOps 'Microsoft.Insights/actionGroups@2023-01-01' = {
  name: 'ag-a15e05-ops'
  location: 'global'
  tags: tags
  properties: {
    groupShortName: 'a15e05ops'
    enabled: true
    emailReceivers: [
      {
        name: 'ops-email'
        emailAddress: 'ops@example.com'
        useCommonAlertSchema: true
      }
    ]
  }
}

resource agOncall 'Microsoft.Insights/actionGroups@2023-01-01' = {
  name: 'ag-a15e05-oncall'
  location: 'global'
  tags: tags
  properties: {
    groupShortName: 'a15e05oc'
    enabled: true
    emailReceivers: [
      {
        name: 'oncall-email'
        emailAddress: 'oncall@example.com'
        useCommonAlertSchema: true
      }
    ]
  }
}

resource metricAlert 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'alert-a15e05-tx'
  location: 'global'
  tags: tags
  properties: {
    description: 'Storage Transactions. Severity 2. Actions: ops.'
    severity: 2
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
        actionGroupId: agOps.id
      }
    ]
  }
}

resource logAlert 'Microsoft.Insights/scheduledQueryRules@2023-12-01' = {
  name: 'alert-a15e05-blob'
  location: location
  tags: tags
  kind: 'LogAlert'
  properties: {
    displayName: 'alert-a15e05-blob'
    description: 'StorageBlobLogs StorageRead. Severity 1. Actions: ops.'
    severity: 1
    enabled: true
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    skipQueryValidation: true
    scopes: [
      logs.id
    ]
    criteria: {
      allOf: [
        {
          query: 'StorageBlobLogs | where Category == "StorageRead"'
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
    actions: {
      actionGroups: [
        agOps.id
      ]
    }
  }
}

resource weekendSuppress 'Microsoft.AlertsManagement/actionRules@2021-08-08' = {
  name: 'apr-a15e05-weekend'
  location: 'global'
  tags: tags
  properties: {
    description: 'Suppress notifications for storage-scoped alerts all day Saturday and Sunday UTC.'
    enabled: true
    scopes: [
      storage.id
    ]
    actions: [
      {
        actionType: 'RemoveAllActionGroups'
      }
    ]
    schedule: {
      timeZone: 'UTC'
      recurrences: [
        {
          recurrenceType: 'Weekly'
          daysOfWeek: [
            'Saturday'
            'Sunday'
          ]
        }
      ]
    }
  }
}

resource sev1Add 'Microsoft.AlertsManagement/actionRules@2021-08-08' = {
  name: 'apr-a15e05-sev1'
  location: 'global'
  tags: tags
  properties: {
    description: 'Add on-call for Sev0 and Sev1. Always on. Resource-group scope.'
    enabled: true
    scopes: [
      resourceGroup().id
    ]
    conditions: [
      {
        field: 'Severity'
        operator: 'Equals'
        values: [
          'Sev0'
          'Sev1'
        ]
      }
    ]
    actions: [
      {
        actionType: 'AddActionGroups'
        actionGroupIds: [
          agOncall.id
        ]
      }
    ]
  }
}

output location string = location
output tags object = tags
