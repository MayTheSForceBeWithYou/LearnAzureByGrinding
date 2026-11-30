# Notes

**Why it is correct.** Existing public zone `zoneName`, then a child `Microsoft.Network/dnsZones/TXT` named `recordName` with `TTL: 3600` and a verification string. No new `dnsZones` resource. Tests grade the compiled literal 3600 (a `ttl` parameter becomes `[parameters('ttl')]` and fails).

**Numbers / SKUs.** API `2018-05-01`. TTL 3600. Azure DNS TXT maps names to arbitrary strings (SPF/DKIM/verification). Source: <https://learn.microsoft.com/azure/dns/dns-zones-records>.

**Alternatives.** A child SRV is the same parent/child motion (`ExpectResources` grades TXT; tests accept TXT or SRV).

**The usual mistake.** Redeploying the whole zone, or putting TTL on each string instead of the record set.
