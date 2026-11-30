using 'up.bicep'

param location = 'eastus'

param tags = {
  course: 'LearnAzureByGrinding'
  unit: 'c2-hub-spoke'
  exercise: 'c2-e01-hub-spoke-network'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

param deployBastion = false
