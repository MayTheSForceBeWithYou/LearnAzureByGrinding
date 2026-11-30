# Notes

**Why it is correct.** Public zone `lagb-a11.net` at `location: 'global'`, child A `www`, child A `mail` (`203.0.113.11`, so the MX target `mail.lagb-a11.net` has an address), MX `mail` preference **10**, apex TXT, all TTL **3600**. No NS delegation resource. `tags: tags` on the zone. Source: <https://learn.microsoft.com/azure/dns/dns-zones-records>. Lab files (`up.bicep`, `up.bicepparam`, `up.ps1`, `down.ps1`) are byte-identical to the starter. The extra `mail` A is allowed: tests require a `www` A and TTL 3600 on every A, not a single A record.

**Numbers / SKUs.** API `Microsoft.Network/dnsZones@2018-05-01`. TTL range 1–2,147,483,647 seconds; 3600 is one hour. Azure DNS supports A, AAAA, CAA, CNAME, MX, NS, PTR, SOA, SRV, and TXT. `www` uses documentation IPv4 `203.0.113.10`. The zone bills even with zero queries.

**Alternatives.** TXT name can be `@` or any relative name; tests accept either. An SRV child is the r01 motion, not this exercise.

**The usual mistake.** Zone location `eastus`, MX preference not 10, or assuming you must own `lagb-a11.net` at a registrar before creating the zone. Delegation: <https://learn.microsoft.com/azure/dns/dns-delegate-domain-azure-dns>.
