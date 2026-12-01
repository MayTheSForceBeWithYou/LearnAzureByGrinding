targetScope = 'resourceGroup'

@description('Neighbour only. This exercise is portal work, recorded in ANSWER.md.')
param location string = resourceGroup().location

output location string = location
