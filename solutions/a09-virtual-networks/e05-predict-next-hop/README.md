# a09-e05-predict-next-hop `[PREDICT]` (S)

## Goal

Read two **constructed** fixtures and write next-hop predictions in `ANSWER.md`. Do not change `main.bicep`. Do not call Azure. Effective routes and next-hop lookups need a **running VM**; these files are labelled constructed, with all-zero subscription IDs.

NSG **rules** are A10. Every NSG in this unit is empty: default rules only, no `securityRules`.

Azure picks a route by **longest prefix match**. Source: <https://learn.microsoft.com/azure/virtual-network/virtual-networks-udr-overview> (How Azure selects a route).

## Fixture 1 — effective routes

`fixtures/effective-route-table.json` is constructed in the shape of `az network nic show-effective-route-table` (`-g` / `-n`). Command reference: <https://learn.microsoft.com/cli/azure/network/nic#az-network-nic-show-effective-route-table>.

The NIC sits at `10.1.0.4` in subnet `10.1.0.0/24` of VNet `10.1.0.0/16`. Routes in the table: VNet local, a more-specific subnet prefix, a peering prefix `10.2.0.0/16`, a UDR `0.0.0.0/0` to a VirtualAppliance at `10.1.0.20`, and the platform host `168.63.129.16/32`.

For each destination, name the **next hop type** (and IP if the hop is an appliance) and which prefix won.

## Fixture 2 — peering list

`fixtures/peering-list.json` is constructed in the shape of `az network vnet peering list`. Command reference: <https://learn.microsoft.com/cli/azure/network/vnet/peering#az-network-vnet-peering-list>. One side is `peeringState: Initiated`. Predict whether VM traffic flows across that peer, and why. Learn: the peering is not established until **both** sides are `Connected`. Source: <https://learn.microsoft.com/azure/virtual-network/virtual-network-manage-peering> (Requirements and constraints). Fixture 1's Active VNetPeering route and fixture 2's `Initiated` peering are separate scenarios, not the same peering.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Do not invent extra CLI output. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## 10.1.0.20`
- `## 10.1.4.9`
- `## 10.2.0.15`
- `## 8.8.8.8`
- `## 168.63.129.16`
- `## 172.16.9.4`
- `## Peering with Initiated on one side`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
