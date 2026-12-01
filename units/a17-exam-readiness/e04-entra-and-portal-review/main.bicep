targetScope = 'resourceGroup'

@description('Neighbour only. Entra test-tenant walkthrough plus personal-subscription portal review, recorded in ANSWER.md.')
param location string = resourceGroup().location

output location string = location
