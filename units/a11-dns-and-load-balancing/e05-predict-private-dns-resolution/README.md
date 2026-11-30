# a11-e05-predict-private-dns-resolution `[PREDICT]` (S)

## Goal

Read `main.bicep` and the **constructed** fixtures. For each VNet, predict whether `api01.svc.lagb.internal` and `sql01.data.lagb.internal` resolve, and to what. Do not change `main.bicep`. Do not call Azure.

Private DNS is visible in a VNet **only** through a virtual network link. Peering does not share a private zone. Auto-registration (`registrationEnabled`) is a separate switch from name resolution. Source: <https://learn.microsoft.com/azure/dns/private-dns-virtual-network-links>.

## Topology in `main.bicep`

Three VNets: `vnet-a11e05-hub` (`10.50.0.0/16`), `vnet-a11e05-app` (`10.51.0.0/16`), `vnet-a11e05-ops` (`10.52.0.0/16`). Hub and app are peered both ways. Ops is not peered.

| Zone | Linked VNets | Auto-registration | Records |
|---|---|---|---|
| `svc.lagb.internal` | hub, app | hub **true**, app **false** | `api01` → `10.51.1.4` |
| `data.lagb.internal` | app only | app **true** | `sql01` → `10.51.2.4` |

Ops has no link to either zone.

## Fixtures

`fixtures/vnet-links.json` and `fixtures/record-sets.json` are constructed in the shape of `az network private-dns link vnet list` and `az network private-dns record-set list`. Command references: <https://learn.microsoft.com/cli/azure/network/private-dns/link/vnet#az-network-private-dns-link-vnet-list>, <https://learn.microsoft.com/cli/azure/network/private-dns/record-set#az-network-private-dns-record-set-list>. Subscription IDs are all-zero (see `fixtures/NOTE.md`).

For each heading, write whether the name resolves from that VNet and the IPv4 if it does (or that it does not). Under **Auto-registration**, say which VNets register VM NICs into which zone.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Do not invent extra CLI output. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## api01.svc.lagb.internal from vnet-a11e05-hub`
- `## api01.svc.lagb.internal from vnet-a11e05-app`
- `## api01.svc.lagb.internal from vnet-a11e05-ops`
- `## sql01.data.lagb.internal from vnet-a11e05-hub`
- `## sql01.data.lagb.internal from vnet-a11e05-app`
- `## sql01.data.lagb.internal from vnet-a11e05-ops`
- `## Auto-registration`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
