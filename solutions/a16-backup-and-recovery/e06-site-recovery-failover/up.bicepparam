using 'up.bicep'

param location = 'eastus'

param targetLocation = 'westus2'

param tags = {
  course: 'LearnAzureByGrinding'
  unit: 'a16-backup-and-recovery'
  exercise: 'a16-e06-site-recovery-failover'
  owner: 'n8'
  expires: '2026-12-31T00:00:00Z'
}

param deploySourceVm = false

// Do not put an SSH key in this file. For the source VM, pass the switch on lab-up instead:
//   pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeploySourceVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub
