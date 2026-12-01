targetScope = 'resourceGroup'

@description('Neighbour only. This exercise is Microsoft practice-assessment work, recorded in ANSWER.md.')
param location string = resourceGroup().location

output location string = location
