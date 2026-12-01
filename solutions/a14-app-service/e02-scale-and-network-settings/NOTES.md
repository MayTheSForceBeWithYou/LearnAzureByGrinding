# Notes

**Why it is correct.** The plan scales from B1/1 to S1/2. The app keeps HTTPS, TLS 1.2, and FtpsOnly, and adds an Allow IP restriction `allow-office` for `203.0.113.0/24` at priority 100. That list is the unit's networking-settings bullet. VNet integration is skipped (Basic+, needs a subnet).

**Numbers / SKUs.** S1 Standard, capacity 2. Standard scale-out max is 10 dedicated instances. Access restrictions: 512 rules per app on every tier.

**Alternatives.** The same Allow rule can live on `Microsoft.Web/sites/config` named `web`. Tests accept siteConfig or that child. A VNet integration (`virtualNetworkSubnetId`) is a different networking control and is not graded here.

**The usual mistake.** Leaving `sku.name` at B1, forgetting `sku.capacity`, or omitting `action: 'Allow'` so the restriction does not match.
