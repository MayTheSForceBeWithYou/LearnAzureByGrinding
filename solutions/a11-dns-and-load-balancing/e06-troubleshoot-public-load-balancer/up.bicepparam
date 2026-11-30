using 'up.bicep'

param location = 'eastus'

param tags = {
  course: 'LearnAzureByGrinding'
  unit: 'a11-dns-and-load-balancing'
  exercise: 'a11-e06-troubleshoot-public-load-balancer'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

param deployBackendVm = false

// Do not put an SSH key in this file. For backend VMs, pass the switch on lab-up instead:
//   pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeployBackendVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub
