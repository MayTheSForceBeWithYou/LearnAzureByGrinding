# a10-e04-predict-nsg-outcome `[PREDICT]` (S)

## Goal

A subnet NSG and a NIC NSG both apply to a web NIC that is a member of `lagb-asg-web`. Predict **allowed or denied** and the **deciding rule** for six flows. Do not change `main.bicep`.

## Default rules (every NSG)

Learn names these six defaults. Source: <https://learn.microsoft.com/azure/virtual-network/network-security-groups-overview> (Default security rules).

Inbound:

| Name | Priority | Source | Dest | Access |
|---|---|---|---|---|
| AllowVnetInBound | 65000 | VirtualNetwork | VirtualNetwork | Allow |
| AllowAzureLoadBalancerInBound | 65001 | AzureLoadBalancer | 0.0.0.0/0 | Allow |
| DenyAllInBound | 65500 | 0.0.0.0/0 | 0.0.0.0/0 | Deny |

Outbound:

| Name | Priority | Source | Dest | Access |
|---|---|---|---|---|
| AllowVnetOutBound | 65000 | VirtualNetwork | VirtualNetwork | Allow |
| AllowInternetOutBound | 65001 | 0.0.0.0/0 | Internet | Allow |
| DenyAllOutBound | 65500 | 0.0.0.0/0 | 0.0.0.0/0 | Deny |

## Evaluation order

Inbound: subnet NSG first, then NIC NSG. Outbound: NIC NSG first, then subnet NSG. Intra-subnet traffic uses the same order. Source: <https://learn.microsoft.com/azure/virtual-network/network-security-group-how-it-works>.

## Topology in `main.bicep`

- Subnet NSG `lagb-nsg-subnet` on subnet `app`: inbound allow TCP 443 from `VirtualNetwork` to ASG `lagb-asg-web` at priority 200, plus defaults.
- NIC NSG `lagb-nsg-nic` (picture it on the web NIC): outbound allow TCP 1433 from `lagb-asg-web` to `lagb-asg-db` at priority 200, plus defaults.
- The web NIC is in `lagb-asg-web`. The db NIC (not in this file) is in `lagb-asg-db` in the same VNet.

For each heading, write Allow or Deny and name the rule that decided it (custom name or a default).

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## Inbound 443 from VirtualNetwork to web NIC`
- `## Inbound 443 from Internet to web NIC`
- `## Inbound 22 from VirtualNetwork to web NIC`
- `## Outbound 1433 from web NIC to db ASG`
- `## Outbound 80 from web NIC to Internet`
- `## Inbound 1433 from Internet to web NIC`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
