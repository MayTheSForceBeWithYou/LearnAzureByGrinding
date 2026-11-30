# Notes

**Why it is correct.** Existing LB `lbName`, then child TCP probe `probeName` on port **5000** and child rule `ruleName` TCP **5000 → 5000** that uses that probe, the given frontend, and the given pool.

**Numbers / SKUs.** Probe interval 5 s, two probes. Rule idle timeout 4 minutes. Child types `Microsoft.Network/loadBalancers/probes` and `.../loadBalancingRules`. Template: <https://learn.microsoft.com/azure/templates/microsoft.network/loadbalancers>.

**Alternatives.** HTTP probe on 5000 with a path is valid if the app answers 200 there. This drill grades TCP.

**The usual mistake.** Rewriting the whole load balancer resource, omitting `probe.id` on the rule, or pointing the probe at a different port than the rule backend. Bicep 0.49.2 types say child probes/rules are existing-only (BCP245/BCP246/BCP073); ARM still accepts the child PUT. Nested `properties.probes` on a whole LB resource would not satisfy `ExpectResources`.
