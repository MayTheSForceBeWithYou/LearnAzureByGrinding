using 'up.bicep'

param location = 'eastus'

param tags = {
  course: 'LearnAzureByGrinding'
  unit: 'a14-app-service'
  exercise: 'a14-e06-custom-domain-and-managed-cert'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

param linuxFxVersion = 'NODE|24-lts'

param customHostName = ''

param deployCustomDomain = false

param deployManagedCertificate = false
