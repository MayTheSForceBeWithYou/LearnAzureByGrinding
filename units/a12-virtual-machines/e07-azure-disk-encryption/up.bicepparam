using 'up.bicep'

param location = 'eastus'

param tags = {
  course: 'LearnAzureByGrinding'
  unit: 'a12-virtual-machines'
  exercise: 'a12-e07-azure-disk-encryption'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

param deployEncryptedVm = false

// Do not put an SSH key in this file. For the encrypted VM, pass the switch on lab-up instead:
//   pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeployEncryptedVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub
