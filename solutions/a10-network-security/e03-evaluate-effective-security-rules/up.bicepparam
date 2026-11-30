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

// Do not put an SSH key in this file. For the test VM, pass the switch on lab-up instead:
//   pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeployTestVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub
