using 'up.bicep'

param location = 'eastus'

param tags = {
  course: 'LearnAzureByGrinding'
  unit: 'a11-dns-and-load-balancing'
  exercise: 'a11-e02-public-dns-zone-records'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

param wwwIpv4 = '203.0.113.10'
