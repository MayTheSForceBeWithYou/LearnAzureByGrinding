# a09-e06-troubleshoot-connectivity `[CLI]` (S)

## Goal

Fill in `Invoke-TroubleshootConnectivity` so it reads a NIC's effective routes and asks Network Watcher for the next hop to a destination.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

These commands need a **running VM**, which costs money. A15 goes deeper on Network Watcher. To run this live, use the A10 r02 lab with `deployTestVm=true`. Tests mock `az`; CI never logs in.

## Constraints

- Call `Assert-LabContext -Scope Resource -LabEnv $LabEnv` **before** any `az` call. Never `az login`, `Connect-AzAccount`, `Connect-MgGraph`, or `az account set`.
- Run `az network nic show-effective-route-table` with `-g` / `-n` (resource group and NIC name). Reference: <https://learn.microsoft.com/cli/azure/network/nic#az-network-nic-show-effective-route-table>. Example on that page: `az network nic show-effective-route-table -g MyResourceGroup -n MyNic`.
- Run `az network watcher show-next-hop` with `--dest-ip`, `--source-ip`, `--vm`, and `-g` (optional `--nic`). Reference: <https://learn.microsoft.com/cli/azure/network/watcher#az-network-watcher-show-next-hop>. Example: `az network watcher show-next-hop -g MyResourceGroup --vm MyVm --source-ip 10.0.0.4 --dest-ip 10.1.0.4`.
- Use the function parameters already passed in. Do not hard-code a subscription.
- The checked-in JSON under `fixtures/` is **constructed**, not a live capture (see `fixtures/NOTE.md`).

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

`Assert-LabContext -Scope Resource -LabEnv $LabEnv` first. Then `az network nic show-effective-route-table -g $ResourceGroup -n $NicName` and `az network watcher show-next-hop --dest-ip $DestIp --source-ip $SourceIp --vm $VmName -g $ResourceGroup`.

</details>
