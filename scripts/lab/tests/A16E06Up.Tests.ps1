# Offline mocked-az tests for A16 e06 up.ps1 -DeploySourceVm / -SshPublicKeyPath.
# Invoke-LabAz is mocked; a throwing global `az` is installed first so CI never reaches the real CLI.
BeforeAll {
    function global:az { throw 'TEST BUG: the real az was called' }
    $labDir = Split-Path $PSScriptRoot -Parent
    Import-Module (Join-Path $labDir 'LabGuard.psm1') -Force
    $script:ExDir = (Resolve-Path (Join-Path $labDir '../../units/a16-backup-and-recovery/e06-site-recovery-failover')).Path
    $script:Up = Join-Path $script:ExDir 'up.ps1'
    $script:LabEnv = [pscustomobject]@{ prefix = 'lagb'; location = 'eastus'; owner = 'n8' }
    $script:Tags = [ordered]@{
        course   = 'LearnAzureByGrinding'
        unit     = 'a16-backup-and-recovery'
        exercise = 'a16-e06-site-recovery-failover'
        owner    = 'n8'
        expires  = '2026-12-31T00:00:00Z'
    }
    $script:Context = [pscustomobject]@{ TenantId = '00000000-0000-0000-0000-000000000000' }
    $script:FakePub = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFAKEKEYFORTESTSONLY not-a-real-key'
    function script:Get-DeployArgs {
        foreach ($row in $script:CallArgs) {
            if ($row.Count -ge 1 -and $row[0] -eq 'deployment') { return @($row) }
        }
        @()
    }
}

AfterAll {
    Remove-Item -Path function:global:az -ErrorAction SilentlyContinue
}

Describe 'a16-e06 up.ps1 DeploySourceVm overrides' {
    BeforeEach {
        $script:CallArgs = [System.Collections.Generic.List[object]]::new()
        $capture = $script:CallArgs
        Mock -ModuleName LabGuard Invoke-LabAz {
            $capture.Add(@($Arguments))
            if ($Arguments.Count -ge 1 -and $Arguments[0] -eq 'group') {
                return [pscustomobject]@{ name = 'created' }
            }
            return [pscustomobject]@{ properties = @{ provisioningState = 'Succeeded' } }
        }
    }

    It 'passes deploySourceVm=true and sshPublicKey after the bicepparam when -DeploySourceVm is set' {
        $pub = Join-Path $TestDrive 'id_ed25519.pub'
        Set-Content -LiteralPath $pub -Value $script:FakePub -NoNewline
        $out = & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv `
            -DeploySourceVm -SshPublicKeyPath $pub *>&1 | Out-String
        $deploy = Get-DeployArgs
        $deploy.Count | Should -BeGreaterThan 0
        $joined = $deploy -join ' '
        $paramFile = Join-Path $script:ExDir 'up.bicepparam'
        $firstParams = [array]::IndexOf($deploy, '--parameters')
        $firstParams | Should -BeGreaterThan -1
        $deploy[$firstParams + 1] | Should -Be $paramFile
        $joined | Should -Match 'deploySourceVm=true'
        $joined | Should -Match ([regex]::Escape("sshPublicKey=$($script:FakePub)"))
        $out | Should -Match ([regex]::Escape($pub))
        $out | Should -Not -Match 'AAAAC3NzaC1lZDI1NTE5AAAAIFAKEKEYFORTESTSONLY'
    }

    It 'does not pass deploySourceVm or sshPublicKey overrides without the switch' {
        & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv *> $null
        $joined = (Get-DeployArgs) -join ' '
        $joined | Should -Match 'deployment group create'
        $joined | Should -Not -Match 'deploySourceVm='
        $joined | Should -Not -Match 'sshPublicKey='
    }

    It 'throws when -DeploySourceVm is set without -SshPublicKeyPath' {
        { & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv -DeploySourceVm } |
            Should -Throw '*SshPublicKeyPath*'
        @(Get-DeployArgs).Count | Should -Be 0
    }

    It 'throws when -SshPublicKeyPath is missing on disk' {
        $missing = Join-Path $TestDrive 'does-not-exist.pub'
        { & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv `
                -DeploySourceVm -SshPublicKeyPath $missing } |
            Should -Throw '*not found*'
        @(Get-DeployArgs).Count | Should -Be 0
    }

    It 'throws when -SshPublicKeyPath does not end in .pub' {
        $notPub = Join-Path $TestDrive 'id_ed25519'
        Set-Content -LiteralPath $notPub -Value $script:FakePub -NoNewline
        { & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv `
                -DeploySourceVm -SshPublicKeyPath $notPub } |
            Should -Throw '*.pub*'
        @(Get-DeployArgs).Count | Should -Be 0
    }
}
