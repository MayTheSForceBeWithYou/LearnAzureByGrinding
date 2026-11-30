# a11-e06-troubleshoot-public-load-balancer `[CLI]` `[PORTAL]` `[LAB]` (M)

## Goal

Fill in `Invoke-TroubleshootPublicLoadBalancer` so it shows a Standard public load balancer, lists its probes, and lists its rules. Then write `ANSWER.md` for the three portal blades that show the same facts.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

These commands need a **load balancer** (and, for live backend health, running VMs), which cost money. To run this live, use the A11 e06 lab. Tests mock `az`; CI never logs in.

## Constraints

- Call `Assert-LabContext -Scope Resource -LabEnv $LabEnv` **before** any `az` call. Never `az login`, `Connect-AzAccount`, `Connect-MgGraph`, or `az account set`.
- Run `az network lb show` with `-g` / `-n`. Reference: <https://learn.microsoft.com/cli/azure/network/lb#az-network-lb-show>. Example: `az network lb show -g MyResourceGroup -n MyLb`.
- Run `az network lb probe list` with `-g` and `--lb-name`. Reference: <https://learn.microsoft.com/cli/azure/network/lb/probe#az-network-lb-probe-list>. Example: `az network lb probe list -g MyResourceGroup --lb-name MyLb`.
- Run `az network lb rule list` with `-g` and `--lb-name`. Reference: <https://learn.microsoft.com/cli/azure/network/lb/rule#az-network-lb-rule-list>. Example: `az network lb rule list -g MyResourceGroup --lb-name MyLb`.
- Use the function parameters. The JSON under `fixtures/` is **constructed** (see `fixtures/NOTE.md`). The constructed probe is on port **8080** while the rule's backend port is **80**.
- `ANSWER.md` headings below. Under **Health probe**, say what the portal load-balancer probe blade lists (protocol, port, path). Under **Load balancing rule**, say frontend port, backend port, pool, and which probe it uses. Under **Backend health**, say that the portal names healthy vs unhealthy members. Learn: <https://learn.microsoft.com/azure/load-balancer/load-balancer-troubleshoot>.

Required `ANSWER.md` headings (exact lines):

- `## Health probe`
- `## Load balancing rule`
- `## Backend health`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

## Lab

Optional. **Cost class:** Standard public Load Balancer (rules + data) plus a Standard static public IP. Optional backend VMs: two Linux `Standard_B1s` with no public IP.

`up.bicep` deploys Standard public LB `lbe-a11e06-*` with a Standard PIP, HTTP probe on `/healthz` port **80**, and rule **80 → 80**. `deployBackendVm` default `false`. There is no location override in `up.bicep`; lab-up overlays `.lab-env.json` location. Backend VMs: Linux `Standard_B1s`, no public IP, SSH-key auth only, password auth off, empty NSGs on the NIC and subnet, auto-shutdown, NICs in `bepool-app`. The optional backend VMs have no `customData` and no web server; the HTTP `/healthz` probe fails by design — that is the troubleshooting scenario. Pass `-DeployBackendVm -SshPublicKeyPath` through lab-up so the public key is a `--parameters` override after `up.bicepparam`. Example: `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -DeployBackendVm -SshPublicKeyPath ~/.ssh/id_ed25519.pub`. Do not put a key in `up.bicepparam`. Never commit a real key.

**Cost class (East US / Global, USD, Retail Prices API, queried 2026-11-29 23:42 UTC).** Month = 730 hours. Official pages: [Load Balancer](https://azure.microsoft.com/pricing/details/load-balancer/), [IP addresses](https://azure.microsoft.com/pricing/details/ip-addresses/), [Linux VMs](https://azure.microsoft.com/pricing/details/virtual-machines/linux/), [Managed Disks](https://azure.microsoft.com/pricing/details/managed-disks/).

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| Standard LB rules | `serviceName eq 'Load Balancer' and meterName eq 'Standard Included LB Rules and Outbound Rules'` | Standard Included LB Rules and Outbound Rules (Global) | **$0.025/hour** |
| Standard static PIP | `serviceName eq 'Virtual Network' and contains(meterName,'Standard IPv4') and armRegionName eq 'eastus'` | Standard IPv4 Static Public IP | **$0.005/hour** |
| Linux B1s | `armSkuName eq 'Standard_B1s' and armRegionName eq 'eastus' and priceType eq 'Consumption'` | Virtual Machines BS Series | **$0.0104/hour** |
| OS disk | `productName eq 'Standard HDD Managed Disks' and meterName eq 'S4 LRS Disk' and armRegionName eq 'eastus'` | S4 LRS Disk | **$1.536/month** (~$0.0021/hour) |

| Combination | Per hour | Per 730 h month |
|---|---|---|
| Standard LB (one rule set) + Standard static PIP | $0.030 | **~$21.90** |
| One 1-hour test session: LB + PIP | **$0.030** | — |
| One 1-hour test session: LB + PIP + two B1s + two S4 disks | **$0.0550** | — |
| Two B1s Linux + two S4 disks (add when `deployBackendVm=true`, left running) | ~$0.0250 | ~$18.25 |

One 1-hour test session with backends arithmetic: `$0.025 + $0.005 + (2 × $0.0104) + (2 × $1.536 / 730) = $0.030 + $0.0208 + $0.004208… = $0.0550`. **Partial hour on the LB rule meter bills as a full hour** ([Load Balancer pricing FAQ](https://azure.microsoft.com/pricing/details/load-balancer/)).

Leaving the Standard LB and PIP running costs about **$22 a month** plus any VMs. Tear down the same day: `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`.

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected. A02's budget must already be in place for `lab-up`.

Live deploy is `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .` after `.lab-env.json` exists and the A02 budget is in place. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure.

<details>
<summary>Hint</summary>

`Assert-LabContext -Scope Resource -LabEnv $LabEnv` first. Then `az network lb show -g $ResourceGroup -n $LbName`, `az network lb probe list -g $ResourceGroup --lb-name $LbName`, and `az network lb rule list -g $ResourceGroup --lb-name $LbName`.

</details>
