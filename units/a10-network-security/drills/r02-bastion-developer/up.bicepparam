using 'up.bicep'

param location = 'eastus'

param tags = {
  course: 'LearnAzureByGrinding'
  unit: 'a10-network-security'
  exercise: 'a10-r02-bastion-developer'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

param bastionSku = 'Basic'

param deployTestVm = false
