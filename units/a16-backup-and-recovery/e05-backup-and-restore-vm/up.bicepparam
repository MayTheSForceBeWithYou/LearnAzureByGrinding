using 'up.bicep'

param location = 'eastus'

param tags = {
  course: 'LearnAzureByGrinding'
  unit: 'a16-backup-and-recovery'
  exercise: 'a16-e05-backup-and-restore-vm'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

param deployProtectedVm = false

// Do not put an SSH key in this file. For the protected VM, pass the switch on lab-up instead:
//   pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeployProtectedVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub
