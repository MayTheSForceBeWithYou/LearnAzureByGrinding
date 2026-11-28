# Notes

**Why it is correct.** Same firewall motion as e01 with two `ipRules` from `allowedIps`. Deny default, AzureServices bypass, `tags: tags`, shared key off.

**Numbers / SKUs.** `Standard_LRS`. Two documentation-range IPv4s in the parameter default.

**Alternatives.** Hard-coding two `ipRules` entries would compile; the tests require the `allowedIps` parameter.

**The usual mistake.** One IP rule, or `defaultAction: 'Allow'`.
