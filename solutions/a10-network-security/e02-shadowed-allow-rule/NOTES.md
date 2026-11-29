# Notes

**Why it is correct.** Swapped priorities: allow 443 from VirtualNetwork is 100, deny is 200. First match wins, so the allow now fires. Sources stay `VirtualNetwork`.

**Numbers / SKUs.** User priorities 100 and 200. Defaults remain 65000/65001/65500.

**Alternatives.** Deleting the deny, or narrowing it off port 443, also unshadows. Do not change the allow source to `*`.

**The usual mistake.** Listing `Azure.NSG.AnyInboundSource` in ExpectDiagnostics — that rule is not in Security L1, and these sources are `VirtualNetwork` anyway.
