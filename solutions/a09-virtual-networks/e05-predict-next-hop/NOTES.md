# Notes

**Why it is correct.** Longest-prefix match on the constructed effective-route fixture, plus the constructed peering list with `peeringState: Initiated`. `main.bicep` is unchanged.

**Numbers / SKUs.** NIC `10.1.0.4` in `10.1.0.0/24` of `10.1.0.0/16`. UDR `0.0.0.0/0` → VirtualAppliance `10.1.0.20` (User, Active); default Internet `0.0.0.0/0` is Invalid. Platform host `168.63.129.16/32` → Internet.

**Alternatives.** `az network watcher show-next-hop` is the live command for the same question; this exercise is offline fixtures only.

**The usual mistake.** Sending `8.8.8.8` to Internet (that default is Invalid) or treating `Initiated` peering as Connected.
