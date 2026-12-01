using 'up.bicep'

param location = 'eastus'

param tags = {
  course: 'LearnAzureByGrinding'
  unit: 'a12-virtual-machines'
  exercise: 'a12-e06-move-vm-resource-group'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

// Do not put an SSH key in this file. Pass it on lab-up instead:
//   pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -SshPublicKeyPath ~/.ssh/id_ed25519.pub
