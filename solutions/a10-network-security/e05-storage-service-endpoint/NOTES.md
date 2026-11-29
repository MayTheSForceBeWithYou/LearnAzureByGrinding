# Notes

**Why it is correct.** Subnet `serviceEndpoints: [{ service: 'Microsoft.Storage' }]`, empty NSG on that subnet, StorageV2 with HTTPS / TLS 1.2 / no public blobs / `allowSharedKeyAccess: false`, `networkAcls.defaultAction: Deny`, `virtualNetworkRules` pointing at the subnet. `lagb` name, no hyphen. `tags: tags`.

**Numbers / SKUs.** `Standard_LRS`. API storage `2023-05-01`, network `2024-05-01`. Existing child subnet is only a symbolic id (`appSubnet.id`); it is not a second subnet resource in the compiled template (avoids BCP120 and a dummy child).

**Alternatives.** A private endpoint (e06) disables the public endpoint instead of filtering it with VNet rules.

**The usual mistake.** Enabling the service endpoint without the account VNet rule (subnet traffic then gets 403), or leaving shared-key access on.
