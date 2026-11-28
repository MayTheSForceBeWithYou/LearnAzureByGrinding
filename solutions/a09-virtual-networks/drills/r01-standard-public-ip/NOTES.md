# Notes

**Why it is correct.** One Standard static IPv4 public IP with `tags: tags`. Basic SKU public IPs were retired on 30 September 2025; Standard allocation is static.

**Numbers / SKUs.** `sku.name: Standard`. `publicIPAllocationMethod: Static`. `publicIPAddressVersion: IPv4`. API `Microsoft.Network/publicIPAddresses@2024-05-01`.

**Alternatives.** Dynamic allocation is Basic-only (retired). IPv6 is a different `publicIPAddressVersion` and is not what the tests grade.

**The usual mistake.** Shipping a Basic SKU, or omitting `tags: tags` so lab-up expiry tags do not flow through.
