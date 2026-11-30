# Offline mocked-az tests for A11 e06 up.ps1 -DeployBackendVm / -SshPublicKeyPath.
# Invoke-LabAz is mocked; a throwing global `az` is installed first so CI never reaches the real CLI.
BeforeAll {
    function global:az { throw 'TEST BUG: the real az was called' }
    $labDir = Split-Path $PSScriptRoot -Parent
    Import-Module (Join-Path $labDir 'LabGuard.psm1') -Force
    $script:ExDir = (Resolve-Path (Join-Path $labDir '../../units/a11-dns-and-load-balancing/e06-troubleshoot-public-load-balancer')).Path
    $script:Up = Join-Path $script:ExDir 'up.ps1'
    $script:LabEnv = [pscustomobject]@{ prefix = 'lagb'; location = 'eastus'; owner = 'n8' }
    $script:Tags = [ordered]@{
        course   = 'LearnAzureByGrinding'
        unit     = 'a11-dns-and-load-balancing'
        exercise = 'a11-e06-troubleshoot-public-load-balancer'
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

Describe 'a11-e06 up.ps1 DeployBackendVm overrides' {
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

    It 'passes deployBackendVm=true and sshPublicKey after the bicepparam when -DeployBackendVm is set' {
        $pub = Join-Path $TestDrive 'id_ed25519.pub'
        Set-Content -LiteralPath $pub -Value $script:FakePub -NoNewline
        $out = & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv `
            -DeployBackendVm -SshPublicKeyPath $pub *>&1 | Out-String
        $deploy = Get-DeployArgs
        $deploy.Count | Should -BeGreaterThan 0
        $joined = $deploy -join ' '
        $paramFile = Join-Path $script:ExDir 'up.bicepparam'
        $firstParams = [array]::IndexOf($deploy, '--parameters')
        $firstParams | Should -BeGreaterThan -1
        $deploy[$firstParams + 1] | Should -Be $paramFile
        $joined | Should -Match 'deployBackendVm=true'
        $joined | Should -Match ([regex]::Escape("sshPublicKey=$($script:FakePub)"))
        $out | Should -Match ([regex]::Escape($pub))
        $out | Should -Not -Match 'AAAAC3NzaC1lZDI1NTE5AAAAIFAKEKEYFORTESTSONLY'
    }

    It 'does not pass deployBackendVm or sshPublicKey overrides without the switch' {
        & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv *> $null
        $joined = (Get-DeployArgs) -join ' '
        $joined | Should -Match 'deployment group create'
        $joined | Should -Not -Match 'deployBackendVm='
        $joined | Should -Not -Match 'sshPublicKey='
    }

    It 'throws when -DeployBackendVm is set without -SshPublicKeyPath' {
        { & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv -DeployBackendVm } |
            Should -Throw '*SshPublicKeyPath*'
        @(Get-DeployArgs).Count | Should -Be 0
    }

    It 'throws when -SshPublicKeyPath is missing on disk' {
        $missing = Join-Path $TestDrive 'does-not-exist.pub'
        { & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv `
                -DeployBackendVm -SshPublicKeyPath $missing } |
            Should -Throw '*not found*'
        @(Get-DeployArgs).Count | Should -Be 0
    }

    It 'throws when -SshPublicKeyPath does not end in .pub' {
        $notPub = Join-Path $TestDrive 'id_ed25519'
        Set-Content -LiteralPath $notPub -Value $script:FakePub -NoNewline
        { & $script:Up -Context $script:Context -Tags $script:Tags -LabEnv $script:LabEnv `
                -DeployBackendVm -SshPublicKeyPath $notPub } |
            Should -Throw '*.pub*'
        @(Get-DeployArgs).Count | Should -Be 0
    }
}
