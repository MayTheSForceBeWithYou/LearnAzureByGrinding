targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a11-dns-and-load-balancing'
  exercise: 'a11-r02-lb-rule-and-probe'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Existing load balancer that receives the probe and rule.')
param lbName string = 'lbi-a11e03-app'

@description('Existing frontend IP configuration name on that load balancer.')
param frontendName string = 'fe-internal'

@description('Existing backend pool name on that load balancer.')
param backendPoolName string = 'bepool-app'

@description('Name of the new TCP probe.')
param probeName string = 'probe-5000'

@description('Name of the new load-balancing rule.')
param ruleName string = 'rule-5000'

output location string = location
output tags object = tags
output lbName string = lbName
output frontendName string = frontendName
output backendPoolName string = backendPoolName
output probeName string = probeName
output ruleName string = ruleName

// ---- Your resources go below this line. ----
