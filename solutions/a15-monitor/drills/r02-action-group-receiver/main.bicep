targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a15-monitor'
  exercise: 'a15-r02-action-group-receiver'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Name of the action group to declare.')
param groupName string = 'ag-a15r02-email'

@description('Email receiver address on the reserved example.com domain.')
param emailAddress string = 'r02-alerts@example.com'

output location string = location
output tags object = tags
output groupName string = groupName
output emailAddress string = emailAddress

// ---- Your resources go below this line. ----
resource ag 'Microsoft.Insights/actionGroups@2023-01-01' = {
  name: groupName
  location: 'global'
  tags: tags
  properties: {
    groupShortName: 'a15r02ag'
    enabled: true
    emailReceivers: [
      {
        name: 'ops-email'
        emailAddress: emailAddress
        useCommonAlertSchema: true
      }
    ]
  }
}
