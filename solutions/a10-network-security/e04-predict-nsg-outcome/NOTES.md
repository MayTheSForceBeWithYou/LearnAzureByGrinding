# Notes

**Why it is correct.** Six-flow predictions against the shipped neighbour: subnet NSG allow 443 from VirtualNetwork to the web ASG (200), NIC NSG allow 1433 from web ASG to db ASG (200), plus defaults 65000/65001/65500. Inbound evaluates subnet then NIC; outbound NIC then subnet. `main.bicep` is unchanged.

**Numbers / SKUs.** Custom 200; defaults AllowVnetInBound 65000, AllowAzureLoadBalancerInBound 65001, DenyAllInBound 65500, AllowVnetOutBound 65000, AllowInternetOutBound 65001, DenyAllOutBound 65500.

**Alternatives.** Live IP flow verify (e03) is the same question against a running VM.

**The usual mistake.** Stopping at the subnet NSG for outbound, or treating missing custom rules as implicit deny instead of falling through to defaults.
