# a10-e03-evaluate-effective-security-rules `[CLI]` `[PORTAL]` (S)

## Goal

Fill in `Invoke-EvaluateEffectiveSecurityRules` so it lists the effective NSGs on a NIC and runs IP flow verify. Then write `ANSWER.md` for the two portal blades that show the same facts.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

These commands need a **running VM**, which costs money. To run this live, use the A10 r02 lab with `deployTestVm=true`. Tests mock `az`; CI never logs in.

## Constraints

- Call `Assert-LabContext -Scope Resource -LabEnv $LabEnv` **before** any `az` call. Never `az login`, `Connect-AzAccount`, `Connect-MgGraph`, or `az account set`.
- Run `az network nic list-effective-nsg` with `-g` / `-n`. Reference: <https://learn.microsoft.com/cli/azure/network/nic#az-network-nic-list-effective-nsg>. Example: `az network nic list-effective-nsg -g MyResourceGroup -n MyNic`.
- Run `az network watcher test-ip-flow` with `--direction`, `--local`, `--protocol`, `--remote`, `--vm` (optional `--nic` and `-g`). Reference: <https://learn.microsoft.com/cli/azure/network/watcher#az-network-watcher-test-ip-flow>. Example: `az network watcher test-ip-flow -g MyResourceGroup --direction Outbound --protocol TCP --local 10.0.0.4:* --remote 10.1.0.4:80 --vm MyVm`.
- Use the function parameters. The JSON under `fixtures/` is **constructed** (see `fixtures/NOTE.md`).
- `ANSWER.md` headings below. Under **Effective security rules**, say what the portal NIC blade lists (subnet NSG + NIC NSG, expanded defaults). Under **IP flow verify**, say that Network Watcher names the deciding rule. Learn points at both views from the how-it-works page: <https://learn.microsoft.com/azure/virtual-network/network-security-group-how-it-works> (Intra-subnet traffic).

Required `ANSWER.md` headings (exact lines):

- `## Effective security rules`
- `## IP flow verify`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

`Assert-LabContext -Scope Resource -LabEnv $LabEnv` first. Then `az network nic list-effective-nsg -g $ResourceGroup -n $NicName` and `az network watcher test-ip-flow --direction $Direction --local $Local --protocol $Protocol --remote $Remote --vm $VmName -g $ResourceGroup`.

</details>
