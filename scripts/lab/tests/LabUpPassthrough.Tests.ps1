# Offline mocked-az tests that lab-up.ps1 forwards optional up.ps1 switches.
# Invoke-LabAz is mocked; a throwing global `az` is installed first so CI never reaches the real CLI.
# Fake SSH public-key strings are used only to assert they are not logged.
BeforeAll {
    function global:az { throw 'TEST BUG: the real az was called' }
    $labDir = Split-Path $PSScriptRoot -Parent
    Import-Module (Join-Path $labDir 'LabGuard.psm1') -Force
    Import-Module (Join-Path $labDir '../../lib/AzGrinding.psd1') -Force
    $script:LabUp = Join-Path $labDir 'lab-up.ps1'
    $script:E06 = (Resolve-Path (Join-Path $labDir '../../units/a11-dns-and-load-balancing/e06-troubleshoot-public-load-balancer')).Path
    $script:A10E03 = (Resolve-Path (Join-Path $labDir '../../units/a10-network-security/e03-evaluate-effective-security-rules')).Path
    $script:A12E06 = (Resolve-Path (Join-Path $labDir '../../units/a12-virtual-machines/e06-move-vm-resource-group')).Path
    $script:A12E07 = (Resolve-Path (Join-Path $labDir '../../units/a12-virtual-machines/e07-azure-disk-encryption')).Path
    $script:A14E06 = (Resolve-Path (Join-Path $labDir '../../units/a14-app-service/e06-custom-domain-and-managed-cert')).Path
    $script:A14Host = 'az104-lab.skopekreep.com'
    $script:Personal = '11111111-1111-1111-1111-111111111111'
    $script:Sub = '22222222-2222-2222-2222-222222222222'
    $script:EntraTest = '33333333-3333-3333-3333-333333333333'
    $script:FakePub = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFAKEKEYFORTESTSONLY not-a-real-key'

    function New-EnvFile {
        $o = [ordered]@{
            expectedTenantId         = $script:Personal
            expectedSubscriptionId   = $script:Sub
            expectedEntraTenantId    = $script:EntraTest
            prefix                   = 'lagb'
            location                 = 'eastus'
            owner                    = 'n8'
            budget                   = @{ name = 'lagb-monthly'; amount = 25 }
            allowedCustomDomains     = @()
            corporatePatterns        = @()
        }
        $p = Join-Path $TestDrive "lab-env-$([guid]::NewGuid().ToString('n')).json"
        $o | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $p
        $p
    }
    function Get-DeployArgs {
        foreach ($row in $script:CallArgs) {
            if ($row.Count -ge 1 -and $row[0] -eq 'deployment') { return @($row) }
        }
        @()
    }
    function Get-CallLines {
        @($script:CallArgs | ForEach-Object { $_ -join ' ' })
    }
}

AfterAll {
    Remove-Item -Path function:global:az -ErrorAction SilentlyContinue
    Remove-Variable -Name LabUpFake, LabAzAcctJson, LabAzTenantJson -Scope Global -ErrorAction SilentlyContinue
}

Describe 'lab-up.ps1 extra-argument pass-through' {
    BeforeEach {
        $script:CallArgs = [System.Collections.Generic.List[object]]::new()
        $capture = $script:CallArgs
        $global:LabUpFake = @{
            'account show'            = [pscustomobject]@{
                id       = $script:Sub
                tenantId = $script:Personal
                user     = [pscustomobject]@{ name = 'maytheforce@gmail.com' }
            }
            'account tenant list'     = @(
                [pscustomobject]@{
                    tenantId      = $script:Personal
                    displayName   = 'Default Directory'
                    defaultDomain = 'maytheforcegmail.onmicrosoft.com'
                    domains       = @('maytheforcegmail.onmicrosoft.com')
                }
            )
            'consumption budget list' = @([pscustomobject]@{ name = 'lagb-monthly'; amount = 25 })
            'group create'            = [pscustomobject]@{ name = 'created' }
            'deployment group create' = [pscustomobject]@{ properties = @{ provisioningState = 'Succeeded' } }
        }
        Mock -ModuleName LabGuard Invoke-LabAz {
            $capture.Add(@($Arguments))
            $line = $Arguments -join ' '
            $key = @($global:LabUpFake.Keys | Where-Object { $line -eq $_ -or $line.StartsWith("$_ ") } | Sort-Object Length -Descending | Select-Object -First 1)
            if (-not $key) { throw "unexpected az call in test: az $line" }
            $global:LabUpFake[$key]
        }
    }

    It 'forwards -DeployBackendVm and -SshPublicKeyPath through lab-up to A11 e06 up.ps1' {
        $pub = Join-Path $TestDrive 'id_ed25519.pub'
        Set-Content -LiteralPath $pub -Value $script:FakePub -NoNewline
        $out = & $script:LabUp -Path $script:E06 -EnvFile (New-EnvFile) -DeployBackendVm -SshPublicKeyPath $pub *>&1 | Out-String
        $LASTEXITCODE | Should -Be 0
        $lines = Get-CallLines
        $lines | Where-Object { $_ -eq 'account show' } | Should -Not -BeNullOrEmpty
        $lines | Where-Object { $_ -eq 'consumption budget list' } | Should -Not -BeNullOrEmpty
        $deploy = Get-DeployArgs
        $deploy.Count | Should -BeGreaterThan 0
        $joined = $deploy -join ' '
        $joined | Should -Match 'deployBackendVm=true'
        $joined | Should -Match ([regex]::Escape("sshPublicKey=$($script:FakePub)"))
        $out | Should -Match ([regex]::Escape($pub))
        $out | Should -Not -Match 'AAAAC3NzaC1lZDI1NTE5AAAAIFAKEKEYFORTESTSONLY'
        $idxAccount = [array]::IndexOf($lines, 'account show')
        $idxBudget = [array]::IndexOf($lines, 'consumption budget list')
        $idxDeploy = ($lines | ForEach-Object { $_ } | Select-String -SimpleMatch 'deployment group create' | Select-Object -First 1)
        $idxAccount | Should -BeGreaterThan -1
        $idxBudget | Should -BeGreaterThan -1
        $idxBudget | Should -BeGreaterThan $idxAccount
    }

    It 'forwards -SshPublicKeyPath through lab-up to A12 e06 up.ps1' {
        $pub = Join-Path $TestDrive 'id_ed25519.pub'
        Set-Content -LiteralPath $pub -Value $script:FakePub -NoNewline
        $out = & $script:LabUp -Path $script:A12E06 -EnvFile (New-EnvFile) -SshPublicKeyPath $pub *>&1 | Out-String
        $LASTEXITCODE | Should -Be 0
        $joined = (Get-DeployArgs) -join ' '
        $joined | Should -Match ([regex]::Escape("sshPublicKey=$($script:FakePub)"))
        $out | Should -Match ([regex]::Escape($pub))
        $out | Should -Not -Match 'AAAAC3NzaC1lZDI1NTE5AAAAIFAKEKEYFORTESTSONLY'
        (Get-CallLines) | Where-Object { $_ -eq 'account show' } | Should -Not -BeNullOrEmpty
        (Get-CallLines) | Where-Object { $_ -eq 'consumption budget list' } | Should -Not -BeNullOrEmpty
    }

    It 'forwards -DeployEncryptedVm and -SshPublicKeyPath through lab-up to A12 e07 up.ps1' {
        $pub = Join-Path $TestDrive 'id_ed25519.pub'
        Set-Content -LiteralPath $pub -Value $script:FakePub -NoNewline
        $out = & $script:LabUp -Path $script:A12E07 -EnvFile (New-EnvFile) -DeployEncryptedVm -SshPublicKeyPath $pub *>&1 | Out-String
        $LASTEXITCODE | Should -Be 0
        $joined = (Get-DeployArgs) -join ' '
        $joined | Should -Match 'deployEncryptedVm=true'
        $joined | Should -Match ([regex]::Escape("sshPublicKey=$($script:FakePub)"))
        $out | Should -Match ([regex]::Escape($pub))
        $out | Should -Not -Match 'AAAAC3NzaC1lZDI1NTE5AAAAIFAKEKEYFORTESTSONLY'
        (Get-CallLines) | Where-Object { $_ -eq 'account show' } | Should -Not -BeNullOrEmpty
        (Get-CallLines) | Where-Object { $_ -eq 'consumption budget list' } | Should -Not -BeNullOrEmpty
    }

    It 'forwards -DeployTestVm and -SshPublicKeyPath through lab-up to A10 e03 up.ps1' {
        $pub = Join-Path $TestDrive 'id_ed25519.pub'
        Set-Content -LiteralPath $pub -Value $script:FakePub -NoNewline
        $out = & $script:LabUp -Path $script:A10E03 -EnvFile (New-EnvFile) -DeployTestVm -SshPublicKeyPath $pub *>&1 | Out-String
        $LASTEXITCODE | Should -Be 0
        $joined = (Get-DeployArgs) -join ' '
        $joined | Should -Match 'deployTestVm=true'
        $joined | Should -Match ([regex]::Escape("sshPublicKey=$($script:FakePub)"))
        $out | Should -Match ([regex]::Escape($pub))
        $out | Should -Not -Match 'AAAAC3NzaC1lZDI1NTE5AAAAIFAKEKEYFORTESTSONLY'
        (Get-CallLines) | Where-Object { $_ -eq 'account show' } | Should -Not -BeNullOrEmpty
        (Get-CallLines) | Where-Object { $_ -eq 'consumption budget list' } | Should -Not -BeNullOrEmpty
    }

    It 'forwards -DeployCustomDomain and -CustomHostName through lab-up to A14 e06 up.ps1' {
        $out = & $script:LabUp -Path $script:A14E06 -EnvFile (New-EnvFile) `
            -DeployCustomDomain -CustomHostName $script:A14Host *>&1 | Out-String
        $LASTEXITCODE | Should -Be 0
        $lines = Get-CallLines
        $lines | Where-Object { $_ -eq 'account show' } | Should -Not -BeNullOrEmpty
        $lines | Where-Object { $_ -eq 'consumption budget list' } | Should -Not -BeNullOrEmpty
        $deploy = Get-DeployArgs
        $deploy.Count | Should -BeGreaterThan 0
        $joined = $deploy -join ' '
        $paramFile = Join-Path $script:A14E06 'up.bicepparam'
        $firstParams = [array]::IndexOf($deploy, '--parameters')
        $firstParams | Should -BeGreaterThan -1
        $deploy[$firstParams + 1] | Should -Be $paramFile
        $joined | Should -Match 'deployCustomDomain=true'
        $joined | Should -Match ([regex]::Escape("customHostName=$($script:A14Host)"))
        $out | Should -Match ([regex]::Escape($script:A14Host))
        $out | Should -Not -Match '(?i)password|secret|sas'
        $idxAccount = [array]::IndexOf($lines, 'account show')
        $idxBudget = [array]::IndexOf($lines, 'consumption budget list')
        $idxAccount | Should -BeGreaterThan -1
        $idxBudget | Should -BeGreaterThan -1
        $idxBudget | Should -BeGreaterThan $idxAccount
    }

    It 'does not pass A14 e06 custom-domain overrides without the switch' {
        & $script:LabUp -Path $script:A14E06 -EnvFile (New-EnvFile) *> $null
        $LASTEXITCODE | Should -Be 0
        $joined = (Get-DeployArgs) -join ' '
        $joined | Should -Match 'deployment group create'
        $joined | Should -Not -Match 'deployCustomDomain='
        $joined | Should -Not -Match 'customHostName='
    }

    It 'does not forward VM switches when they are omitted' {
        & $script:LabUp -Path $script:E06 -EnvFile (New-EnvFile) *> $null
        $LASTEXITCODE | Should -Be 0
        $joined = (Get-DeployArgs) -join ' '
        $joined | Should -Match 'deployment group create'
        $joined | Should -Not -Match 'deployBackendVm='
        $joined | Should -Not -Match 'sshPublicKey='
    }

    It 'rejects an unknown extra parameter (exit 2) before any az call' {
        $out = & $script:LabUp -Path $script:E06 -EnvFile (New-EnvFile) -BogusLabSwitch *>&1 | Out-String
        $LASTEXITCODE | Should -Be 2
        $out | Should -Match 'unknown argument'
        $out | Should -Match 'BogusLabSwitch'
        @(Get-CallLines).Count | Should -Be 0
        @(Get-DeployArgs).Count | Should -Be 0
    }

    It 'still runs the budget gate before up.ps1 when extra switches are present' {
        $global:LabUpFake['consumption budget list'] = @()
        $pub = Join-Path $TestDrive 'id_ed25519.pub'
        Set-Content -LiteralPath $pub -Value $script:FakePub -NoNewline
        $out = & $script:LabUp -Path $script:E06 -EnvFile (New-EnvFile) -DeployBackendVm -SshPublicKeyPath $pub *>&1 | Out-String
        $LASTEXITCODE | Should -Be 3
        $out | Should -Match "no subscription budget named 'lagb-monthly'"
        @(Get-DeployArgs).Count | Should -Be 0
        $out | Should -Not -Match 'AAAAC3NzaC1lZDI1NTE5AAAAIFAKEKEYFORTESTSONLY'
    }

    It 'forwards pwsh -File colon form -DeployBackendVm:true and -SshPublicKeyPath:/path.pub' {
        $pub = Join-Path $TestDrive 'id_ed25519.pub'
        Set-Content -LiteralPath $pub -Value $script:FakePub -NoNewline
        $out = & $script:LabUp -Path $script:E06 -EnvFile (New-EnvFile) -DeployBackendVm:true -SshPublicKeyPath:$pub *>&1 | Out-String
        $LASTEXITCODE | Should -Be 0
        $joined = (Get-DeployArgs) -join ' '
        $joined | Should -Match 'deployBackendVm=true'
        $joined | Should -Match ([regex]::Escape("sshPublicKey=$($script:FakePub)"))
        $out | Should -Not -Match 'AAAAC3NzaC1lZDI1NTE5AAAAIFAKEKEYFORTESTSONLY'
    }

    It 'treats -DeployBackendVm:false and :0 as off, and :1 as on' {
        $pub = Join-Path $TestDrive 'id_ed25519.pub'
        Set-Content -LiteralPath $pub -Value $script:FakePub -NoNewline
        & $script:LabUp -Path $script:E06 -EnvFile (New-EnvFile) -DeployBackendVm:false -SshPublicKeyPath:$pub *> $null
        $LASTEXITCODE | Should -Be 0
        ((Get-DeployArgs) -join ' ') | Should -Not -Match 'deployBackendVm='
        $script:CallArgs.Clear()
        & $script:LabUp -Path $script:E06 -EnvFile (New-EnvFile) -DeployBackendVm:0 -SshPublicKeyPath:$pub *> $null
        $LASTEXITCODE | Should -Be 0
        ((Get-DeployArgs) -join ' ') | Should -Not -Match 'deployBackendVm='
        $script:CallArgs.Clear()
        & $script:LabUp -Path $script:E06 -EnvFile (New-EnvFile) -DeployBackendVm:1 -SshPublicKeyPath:$pub *> $null
        $LASTEXITCODE | Should -Be 0
        ((Get-DeployArgs) -join ' ') | Should -Match 'deployBackendVm=true'
    }
}

Describe 'Invoke-LabAz redacts secrets when deployment fails' {
    It 'does not put sshPublicKey contents in the thrown error or captured output' {
        $key = $script:FakePub
        function global:az {
            param([Parameter(ValueFromRemainingArguments)][object[]]$AzRemaining)
            $cmd = @($AzRemaining | Where-Object { $_ -notin @('--only-show-errors', '--output', 'json') })
            $line = $cmd -join ' '
            if ($line -eq 'account show') {
                $global:LASTEXITCODE = 0
                return '{"id":"22222222-2222-2222-2222-222222222222","tenantId":"11111111-1111-1111-1111-111111111111","user":{"name":"maytheforce@gmail.com"}}'
            }
            $global:LASTEXITCODE = 1
            "ERROR az $line"
        }
        $err = $null
        try {
            Invoke-LabAz -Arguments @('deployment', 'group', 'create', '--parameters', "sshPublicKey=$key")
        } catch {
            $err = [string]$_.Exception.Message
        }
        $err | Should -Not -BeNullOrEmpty
        $err | Should -Match 'sshPublicKey=<redacted>'
        $err | Should -Not -Match 'AAAAC3NzaC1lZDI1NTE5AAAAIFAKEKEYFORTESTSONLY'
        $err | Should -Not -Match ([regex]::Escape($key))
    }

    It 'lab-up catch does not print the key when az deployment group create fails' {
        $pub = Join-Path $TestDrive 'id_ed25519.pub'
        Set-Content -LiteralPath $pub -Value $script:FakePub -NoNewline
        $global:LabAzAcctJson = '{"id":"22222222-2222-2222-2222-222222222222","tenantId":"11111111-1111-1111-1111-111111111111","user":{"name":"maytheforce@gmail.com"}}'
        $global:LabAzTenantJson = '[{"tenantId":"11111111-1111-1111-1111-111111111111","displayName":"Default Directory","defaultDomain":"maytheforcegmail.onmicrosoft.com","domains":["maytheforcegmail.onmicrosoft.com"]}]'
        function global:az {
            param([Parameter(ValueFromRemainingArguments)][object[]]$AzRemaining)
            $cmd = @($AzRemaining | Where-Object { $_ -notin @('--only-show-errors', '--output', 'json') })
            $line = $cmd -join ' '
            if ($line -eq 'account show') { $global:LASTEXITCODE = 0; return $global:LabAzAcctJson }
            if ($line -eq 'account tenant list') { $global:LASTEXITCODE = 0; return $global:LabAzTenantJson }
            if ($line -eq 'consumption budget list') { $global:LASTEXITCODE = 0; return '[{"name":"lagb-monthly","amount":"25"}]' }
            if ($line.StartsWith('group create')) { $global:LASTEXITCODE = 0; return '{"name":"created"}' }
            if ($line.StartsWith('deployment group create')) {
                $global:LASTEXITCODE = 1
                return "ERROR az $line"
            }
            $global:LASTEXITCODE = 1
            "unexpected az $line"
        }
        $out = & $script:LabUp -Path $script:E06 -EnvFile (New-EnvFile) -DeployBackendVm -SshPublicKeyPath $pub *>&1 | Out-String
        $LASTEXITCODE | Should -Be 1
        $out | Should -Match 'sshPublicKey=<redacted>'
        $out | Should -Not -Match 'AAAAC3NzaC1lZDI1NTE5AAAAIFAKEKEYFORTESTSONLY'
        $out | Should -Not -Match ([regex]::Escape($script:FakePub))
    }
}
