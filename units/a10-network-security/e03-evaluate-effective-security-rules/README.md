# a10-e03-evaluate-effective-security-rules `[CLI]` `[PORTAL]` `[LAB]` (M)

## Goal

Fill in `Invoke-EvaluateEffectiveSecurityRules` so it lists the effective NSGs on a NIC and runs IP flow verify. Then write `ANSWER.md` for the two portal blades that show the same facts.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

These commands need a **running VM**, which costs money. To run this live, use the A10 e03 lab with `deployTestVm=true`. Tests mock `az`; CI never logs in.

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

## Lab

Optional. **Cost class:** Bastion Basic or Standard plus a Standard static public IP. Developer is not offered here: Learn's Developer region list does not include East US (checked 2026-11-28; East US 2 is listed), and course labs use East US. Source: <https://learn.microsoft.com/azure/bastion/bastion-sku-comparison> (Regional availability).

`up.bicep` params: `bastionSku` allowed `Basic` / `Standard` (default **Basic**); `deployTestVm` default `false`. Basic and Standard add `AzureBastionSubnet` `/26` and a Standard static PIP. There is no location override in `up.bicep`; lab-up overlays `.lab-env.json` location. A connection test needs the VM: Linux `Standard_B1s`, no public IP, SSH-key auth only, password auth off, empty NSGs on the NIC and subnet, auto-shutdown. Pass `-DeployTestVm -SshPublicKeyPath` through lab-up so the public key is a `--parameters` override after `up.bicepparam`. Example: `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeployTestVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub`. Do not put a key in `up.bicepparam`. Never commit a real key.

**Cost class (East US, USD, Retail Prices API, queried 2026-11-28 21:04 UTC).** Month = 730 hours. Official pages: [Bastion](https://azure.microsoft.com/pricing/details/azure-bastion/), [IP addresses](https://azure.microsoft.com/pricing/details/ip-addresses/), [Linux VMs](https://azure.microsoft.com/pricing/details/virtual-machines/linux/), [Managed Disks](https://azure.microsoft.com/pricing/details/managed-disks/), [Private Link](https://azure.microsoft.com/pricing/details/private-link/).

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| Bastion Gateway | `serviceName eq 'Azure Bastion' and contains(meterName,'Gateway') and armRegionName eq 'eastus'` | Basic Gateway $0.19/hour; Standard Gateway $0.29/hour; Standard Additional Gateway $0.14/hour | as listed |
| Standard static PIP | `serviceName eq 'Virtual Network' and contains(meterName,'Standard IPv4') and armRegionName eq 'eastus'` | Standard IPv4 Static Public IP | $0.005/hour |
| Linux B1s | `armSkuName eq 'Standard_B1s' and armRegionName eq 'eastus' and priceType eq 'Consumption'` | Virtual Machines BS Series | $0.0104/hour |
| OS disk | `productName eq 'Standard HDD Managed Disks' and meterName eq 'S4 LRS Disk' and armRegionName eq 'eastus'` | S4 LRS Disk | $1.536/month (~$0.0021/hour) |
| Private endpoint (context) | `contains(productName,'Private Link') and (armRegionName eq 'eastus' or armRegionName eq 'Global')` | Standard Private Endpoint (Global) | $0.01/hour |

| Combination | Per hour | Per 730 h month |
|---|---|---|
| Basic + Standard static PIP | $0.195 | **~$142.35** |
| Standard + Standard static PIP (base includes two instances) | $0.295 | **~$215.35** |
| One 1-hour test session: Basic + PIP + B1s + S4 disk | **$0.2075** | — |
| B1s Linux + S4 disk (add when `deployTestVm=true`, left running) | ~$0.0125 | ~$9.13 |

One 1-hour test session arithmetic: `$0.19 + $0.005 + $0.0104 + ($1.536 / 730) = $0.19 + $0.005 + $0.0104 + $0.002104… = $0.2075`.

Leaving Basic or Standard running costs about **$140–$220 a month plus the IP**. Tear down the same day: `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`.

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected. A02's budget must already be in place for `lab-up`.

Live deploy is `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .` after `.lab-env.json` exists and the A02 budget is in place. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure.

<details>
<summary>Hint</summary>

`Assert-LabContext -Scope Resource -LabEnv $LabEnv` first. Then `az network nic list-effective-nsg -g $ResourceGroup -n $NicName` and `az network watcher test-ip-flow --direction $Direction --local $Local --protocol $Protocol --remote $Remote --vm $VmName -g $ResourceGroup`.

</details>
