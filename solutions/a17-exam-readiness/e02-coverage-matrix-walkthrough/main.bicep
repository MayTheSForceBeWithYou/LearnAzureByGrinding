targetScope = 'resourceGroup'

@description('Neighbour only. Walk the coverage matrix in docs/SPEC.md section 5.3 into ANSWER.md. Do not change this file.')
param location string = resourceGroup().location

output location string = location
