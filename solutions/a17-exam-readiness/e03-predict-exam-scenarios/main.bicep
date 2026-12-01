targetScope = 'resourceGroup'

@description('Neighbour only. Predict exam-style outcomes from fixtures/scenarios.json into ANSWER.md. Do not change this file.')
param location string = resourceGroup().location

output location string = location
