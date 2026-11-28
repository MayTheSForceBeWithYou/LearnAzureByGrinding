BeforeAll {
    $root = $PSScriptRoot
    while ($root -and -not (Test-Path (Join-Path $root 'lib/AzGrinding.psd1'))) { $root = Split-Path $root -Parent }
    Import-Module (Join-Path $root 'lib/AzGrinding.psd1') -Force
    $manifest = Get-ExerciseManifest -Path $PSScriptRoot
    $template = Get-CompiledTemplate -Directory $PSScriptRoot -Entry $manifest.Entry

    # Pester 5 It-blocks do not see script-level functions; put helpers on script: here.
    function script:ConvertTo-CidrRange {
        param([Parameter(Mandatory)][string]$Cidr)
        $slashAt = $Cidr.IndexOf('/')
        $addr = $Cidr.Substring(0, $slashAt)
        $prefixLen = [int]$Cidr.Substring($slashAt + 1)
        $octets = $addr.Split('.')
        # Multiply rather than -shl: PowerShell types 0xFFFFFFFF as Int32 -1, so [uint64]0xFFFFFFFF throws.
        $ip = ([uint32]$octets[0] * [uint32]16777216) + ([uint32]$octets[1] * [uint32]65536) + ([uint32]$octets[2] * [uint32]256) + [uint32]$octets[3]
        $shift = 32 - $prefixLen
        $mask = if ($prefixLen -eq 0) { [uint32]0 } elseif ($prefixLen -eq 32) { [uint32]::MaxValue } else { [uint32]([uint32]::MaxValue -shl $shift) }
        $start = $ip -band $mask
        $wildcard = [uint32]::MaxValue -bxor $mask
        $end = $start + $wildcard
        [pscustomobject]@{ Start = $start; End = $end }
    }

    function script:Test-CidrOverlap {
        param($Left, $Right)
        -not (($Left.End -lt $Right.Start) -or ($Right.End -lt $Left.Start))
    }
}

Describe 'a09-e03-overlapping-address-space' {
    It 'still declares two VNets and both peerings' {
        @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks').Count | Should -Be 2
        @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings').Count | Should -Be 2
    }

    It 'uses non-overlapping address prefixes on the two VNets' {
        $vnets = @(Get-TemplateResources -Template $template -Type 'Microsoft.Network/virtualNetworks')
        $ranges = foreach ($vnet in $vnets) {
            foreach ($prefix in @($vnet.Resource.properties.addressSpace.addressPrefixes)) {
                ConvertTo-CidrRange -Cidr "$prefix"
            }
        }
        $ranges.Count | Should -BeGreaterThan 1
        $overlap = $false
        for ($i = 0; $i -lt $ranges.Count; $i++) {
            for ($j = $i + 1; $j -lt $ranges.Count; $j++) {
                if (Test-CidrOverlap -Left $ranges[$i] -Right $ranges[$j]) { $overlap = $true }
            }
        }
        $overlap | Should -BeFalse
    }
}
