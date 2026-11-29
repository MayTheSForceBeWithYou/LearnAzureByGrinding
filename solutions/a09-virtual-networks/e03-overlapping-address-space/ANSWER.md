# a09-e03-overlapping-address-space

## What was wrong
Both VNets used address space `10.0.0.0/16`. Hub subnet `10.0.0.0/24` and spoke subnet `10.0.1.0/24` sat inside that same `/16`.

## Mechanism
Peering requires non-overlapping IP address spaces; overlap is a hard stop and the peering cannot be created. That is separate from peering state: the first side stays `Initiated` until the second side exists, and the peering is not established until both are `Connected`. Source: <https://learn.microsoft.com/azure/virtual-network/virtual-network-manage-peering> (Requirements and constraints).

## Which tool showed it
Pester `uses non-overlapping address prefixes on the two VNets`. No `Azure.Pillar.Security.L1` rule fires on overlapping prefixes.
