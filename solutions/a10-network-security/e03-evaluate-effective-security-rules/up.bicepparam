using 'up.bicep'

param location = 'eastus'

param tags = {
  course: 'LearnAzureByGrinding'
  unit: 'a10-network-security'
  exercise: 'a10-e03-evaluate-effective-security-rules'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

param bastionSku = 'Basic'

param deployTestVm = false
