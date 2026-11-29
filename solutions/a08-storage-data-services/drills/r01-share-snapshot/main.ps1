#Requires -Version 7.4
# Snapshot a file share through ARM (share-rm) and list snapshots. Tests mock `az`.
Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

function Invoke-FileShareSnapshot {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]$LabEnv,
        [Parameter(Mandatory)][string]$AccountName,
        [Parameter(Mandatory)][string]$ResourceGroup,
        [Parameter(Mandatory)][string]$ShareName
    )

    # ---- Your resources go below this line. ----
    Assert-LabContext -Scope Resource -LabEnv $LabEnv
    # Preview: https://learn.microsoft.com/cli/azure/storage/share-rm#az-storage-share-rm-snapshot
    az storage share-rm snapshot --name $ShareName --storage-account $AccountName --resource-group $ResourceGroup | Out-Null
    # https://learn.microsoft.com/cli/azure/storage/share-rm#az-storage-share-rm-list
    az storage share-rm list --storage-account $AccountName --resource-group $ResourceGroup --include-snapshot
}
