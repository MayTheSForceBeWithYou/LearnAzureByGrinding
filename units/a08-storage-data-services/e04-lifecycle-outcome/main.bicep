targetScope = 'resourceGroup'

@description('Neighbour only. Predict lifecycle outcomes into ANSWER.md. Do not change this file.')
param location string = resourceGroup().location

output location string = location
