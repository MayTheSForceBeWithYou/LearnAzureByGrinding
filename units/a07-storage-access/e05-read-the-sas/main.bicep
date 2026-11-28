targetScope = 'resourceGroup'

@description('Neighbour only. Predict SAS query-string fields into ANSWER.md. Do not change this file.')
param location string = resourceGroup().location

output location string = location
