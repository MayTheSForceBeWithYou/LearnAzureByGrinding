targetScope = 'resourceGroup'

@description('Neighbour only. This exercise is portal + CLI walkthrough, recorded in ANSWER.md. Do not change this file. Do not create new billable resources by default.')
param location string = resourceGroup().location

output location string = location
