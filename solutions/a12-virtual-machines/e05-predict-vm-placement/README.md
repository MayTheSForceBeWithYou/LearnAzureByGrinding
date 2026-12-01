# a12-e05-predict-vm-placement `[PREDICT]` (S)

## Goal

Read `main.bicep` and the **constructed** fixtures. Predict which VMs survive a single-zone outage, and which VMs share a fault domain. Do not change `main.bicep`. Do not call Azure.

This exercise is `[PREDICT]` only. There is no `[LAB]`, no `up.bicep`, and these neighbour VMs are **never deployed live**. SPEC 10 requires auto-shutdown on every lab VM; it is omitted here because this file is an offline placement fixture, not a lab.

Availability zones are physically separate datacenters in a region. A VM deployed to a zone is down if that zone is lost; replicas in other zones keep running. Source: <https://learn.microsoft.com/azure/virtual-machines/availability#availability-zones>.

An availability set spreads member VMs across fault domains (shared power and network switch) and update domains. Each set can have up to 3 fault domains and 20 update domains; those counts cannot change after create. Source: <https://learn.microsoft.com/azure/virtual-machines/availability-set-overview>.

A VM is placed in an availability **zone** or an availability **set**, not both: zonal VMs set `zones` and do not set `properties.availabilitySet`. Source: availability-set overview (sets vs zones) and the VM resource (`zones` vs `availabilitySet`): <https://learn.microsoft.com/azure/templates/microsoft.compute/virtualmachines>.

## Topology in `main.bicep`

Three Linux VMs and one availability set:

| Resource | Placement |
|---|---|
| `vm-a12e05-web` | zone **1** (no availability set) |
| `vm-a12e05-app` | zone **2** (no availability set) |
| `vm-a12e05-db` | zone **3** (no availability set) |
| `avail-a12e05` | 2 fault domains, 5 update domains, **no member VMs** |

## Fixtures

`fixtures/vm-list.json` and `fixtures/availability-set.json` are constructed in the shape of `az vm list` and `az vm availability-set show`. Command references: <https://learn.microsoft.com/cli/azure/vm#az-vm-list>, <https://learn.microsoft.com/cli/azure/vm/availability-set#az-vm-availability-set-show>. Subscription IDs are all-zero (see `fixtures/NOTE.md`).

Under each **outage survivors** heading, name which of web/app/db stay up if that zone fails (and which one is down). Under **Shared fault domain**, say whether any two of these VMs share a fault domain through `avail-a12e05`. Under **Availability set versus zones**, say why these three VMs are not in the set.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Do not invent extra CLI output. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## Zone 1 outage survivors`
- `## Zone 2 outage survivors`
- `## Zone 3 outage survivors`
- `## Shared fault domain`
- `## Availability set versus zones`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
