# a10-e02-shadowed-allow-rule

## What was wrong
`deny-https-from-vnet` at priority **100** matched inbound TCP 443 from `VirtualNetwork` before `allow-https-from-vnet` at **200**, so the allow never fired.

## Mechanism
NSG rules are processed in priority order: lower numbers first. Once traffic matches a rule, processing stops. Source: <https://learn.microsoft.com/azure/virtual-network/network-security-groups-overview> (Security rules). Swapping to allow 100 / deny 200 lets the allow match first.

## Which tool showed it
Pester `does not let a deny at a lower priority number shadow the HTTPS allow`. No `Azure.Pillar.Security.L1` rule fired on the starter (`Azure.NSG.AnyInboundSource` is not labelled L1 in PSRule.Rules.Azure 1.47.0).
