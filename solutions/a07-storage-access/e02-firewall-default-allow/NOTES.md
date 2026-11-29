# Notes

**Why it is correct.** `networkAcls.defaultAction` is `Deny`. The IP rule stays. Shared key stays false. No PSRule suppression.

**Numbers / SKUs.** Unchanged `Standard_LRS`. `Azure.Storage.Firewall` is real in PSRule.Rules.Azure 1.47.0 but is **not** in Security L1, so it is not in `ExpectDiagnostics`; Pester grades the default action.

**Alternatives.** Replacing the IP with a different allow-list entry would still pass if `defaultAction` is Deny; the advertised defect is the default.

**The usual mistake.** Putting `Azure.Storage.Firewall` in `ExpectDiagnostics` (verify-all would fail the starter for extra diagnostics) or dropping the `ipRules` entry while flipping the default.
