targetScope = 'resourceGroup'

@description('Neighbour only. This exercise is portal TLS + undelegated Azure DNS, and CLI backup, recorded in ANSWER.md.')
param location string = resourceGroup().location

output location string = location
