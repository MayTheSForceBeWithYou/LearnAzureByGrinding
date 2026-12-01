# a12-e06-move-vm-resource-group `[CLI]` `[PORTAL]` `[LAB]` (M)

## Goal

Move VM `vm-a12e06-*` from resource group `rg-a12e06-source` to `rg-a12e06-target`. Do it once with the CLI and once in the portal (the live lab, or walk through the blades from Learn). Record what moved, what had to move with the VM, and how a subscription move and a region move differ. Do not change `main.bicep`.

`main.bicep` is a neighbour: Linux `Standard_B1s`, no public IP, auto-shutdown, SSH-key auth. It is the VM you would move. Tests do not grade a script; `ANSWER.md` headings are the graded artefact.

## Constraints

- CLI: `az resource move --destination-group` with `--ids` of the top-level resources. Child resources (VM extensions) move with the parent and cannot be moved alone. Source: <https://learn.microsoft.com/azure/azure-resource-manager/management/move-resource-group-and-subscription>. Example shape: `az resource move --destination-group newgroup --ids $vm $nic $osdisk $schedule`.
- Portal: open the **source resource group**, select the resources, **Move** → **Move to another resource group**. The same Move button also offers **Move to another subscription** and **Move to a new region**. Region uses Azure Resource Mover, not `az resource move`. Source: the same page (Use the Azure portal) and <https://learn.microsoft.com/azure/resource-mover/overview>.
- Across **resource groups in the same subscription**, specify the VM and its dependents that must change group: typically the VM, NIC, managed OS disk, **and** the DevTest Labs auto-shutdown schedule. That schedule is a separate top-level `Microsoft.DevTestLab/schedules` resource (`shutdown-computevm-*`), not a VM child. Include it in `--ids` (or select it in the portal) so auto-shutdown follows the VM; if you omit it, recreate it in the target group after the move. Learn move-support-resources lists `Microsoft.DevTestLab/schedules` as movable across resource groups and subscriptions, not regions: <https://learn.microsoft.com/azure/azure-resource-manager/management/move-support-resources>. The virtual network can stay. Across **subscriptions**, the VM and its dependent resources must already sit in one resource group and move together; if the VM is in an existing VNet, the VNet and all of its dependents must move too. Source: <https://learn.microsoft.com/azure/azure-resource-manager/management/move-resource-group-and-subscription> (checklist item 10) and <https://learn.microsoft.com/azure/azure-resource-manager/management/move-limitations/virtual-machines-move-limitations>.
- Across **regions**, use Azure Resource Mover (validate dependencies, initial move, commit or discard). `az resource move` does not change region. Source: <https://learn.microsoft.com/azure/resource-mover/overview>.
- Availability-set VMs cannot be moved individually. ADE VMs must be deallocated to change resource group, and encryption must be disabled to change subscription. This neighbour VM has neither. Source: VM move limitations page above.
- `ANSWER.md` uses the headings below. Do not invent CLI JSON. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## CLI move`
- `## Portal move`
- `## What moves together`
- `## Subscription versus region`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

## Lab

Optional. **Cost class:** one Linux `Standard_B1s` with a Standard HDD OS disk (S4) and no public IP, plus auto-shutdown.

`up.bicep` deploys `vm-a12e06-*` (`Standard_B1s`, Canonical Ubuntu 22.04 LTS gen2, no public IP, SSH-key auth, empty NSGs, auto-shutdown 1900 Pacific Standard Time) into the lab resource group (the **source**). `up.ps1` also creates an empty **target** resource group tagged for this exercise so you can run `az resource move` for real. Pass `-SshPublicKeyPath` through lab-up; the public key is a `--parameters` override after `up.bicepparam`. Example: `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -SshPublicKeyPath ~/.ssh/id_ed25519.pub`. Do not put a key in `up.bicepparam`. Never commit a real key.

The live source group is `lagb-a12-e06-move-vm-resource-group` (from `.lab-env.json` prefix + exercise id), not the constructed name `rg-a12e06-source`. The live target is that name plus `-tgt`. Use those live names when you actually move; write `rg-a12e06-source` / `rg-a12e06-target` in `ANSWER.md` for the scenario.

**Cost class (East US, USD, Retail Prices API, queried 2026-12-01 03:37 UTC).** Month = 730 hours. Official pages: [Linux VMs](https://azure.microsoft.com/pricing/details/virtual-machines/linux/), [Managed Disks](https://azure.microsoft.com/pricing/details/managed-disks/).

Queries (all `currencyCode=USD`, `https://prices.azure.com/api/retail/prices?$filter=`):

| What | `$filter` | Meter used | Rate |
|---|---|---|---|
| Linux B1s | `armSkuName eq 'Standard_B1s' and armRegionName eq 'eastus' and priceType eq 'Consumption' and productName eq 'Virtual Machines BS Series'` | Virtual Machines BS Series / B1s | **$0.0104/hour** |
| OS disk | `productName eq 'Standard HDD Managed Disks' and meterName eq 'S4 LRS Disk' and armRegionName eq 'eastus'` | S4 LRS Disk | **$1.536/month** (~$0.0021/hour) |

| Combination | Per hour | Per 730 h month |
|---|---|---|
| One B1s Linux + one S4 disk | ~$0.0125 | **~$9.13** |
| One 1-hour test session | **~$0.0125** | — |

One 1-hour session arithmetic: `$0.0104 + ($1.536 / 730) = $0.0104 + $0.002104… = $0.0125`. Auto-shutdown at 1900 Pacific stops compute after hours; the OS disk keeps billing until you delete the group.

Leaving the VM running costs about **$9 a month**. Tear down the same day: `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`. That deletes **both** the source and target groups (the VM may already sit in the target after you move it).

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource groups are affected. A02's budget must already be in place for `lab-up`.

Live deploy is `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path . -SshPublicKeyPath ~/.ssh/id_ed25519.pub` after `.lab-env.json` exists and the A02 budget is in place. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure.
