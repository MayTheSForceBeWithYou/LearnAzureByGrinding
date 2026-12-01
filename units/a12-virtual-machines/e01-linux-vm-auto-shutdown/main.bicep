targetScope = 'resourceGroup'

@description('Azure region for the resources.')
param location string = resourceGroup().location

@description('Course tags from SPEC 10.2.')
param tags object = {
  course: 'LearnAzureByGrinding'
  unit: 'a12-virtual-machines'
  exercise: 'a12-e01-linux-vm-auto-shutdown'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

@description('Admin username for the Linux VM. Pair with a @secure() sshPublicKey parameter at deploy time; never store a key in this file.')
param adminUsername string = 'azureuser'

output location string = location
output tags object = tags
output adminUsername string = adminUsername

// ---- Your resources go below this line. ----
