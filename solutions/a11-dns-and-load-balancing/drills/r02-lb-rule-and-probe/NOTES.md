# Notes

**Why it is correct.** One `Microsoft.Network/loadBalancers` named `lbName` with nested `properties.probes` (TCP port **5000**) and `properties.loadBalancingRules` (TCP **5000 → 5000**). The rule's `probe.id` is `resourceId('Microsoft.Network/loadBalancers/probes', lbName, probeName)`. Frontend and pool names come from the parameters so the rule can bind.

**Numbers / SKUs.** Standard Regional SKU. Probe interval 5 s, two probes. Rule idle timeout 4 minutes. Template: <https://learn.microsoft.com/azure/templates/microsoft.network/loadbalancers>.

**Alternatives.** HTTP probe on 5000 with a path is valid if the app answers 200 there. This drill grades TCP. `probe.id` may also include the probe name (tests accept resourceId or name).

**The usual mistake.** Declaring child resources `Microsoft.Network/loadBalancers/probes` or `.../loadBalancingRules`. Learn's template reference says the probes type is **read-only and cannot be deployed** (<https://learn.microsoft.com/azure/templates/microsoft.network/loadbalancers/probes>); the same applies to load-balancing rules (<https://learn.microsoft.com/azure/templates/microsoft.network/loadbalancers/loadbalancingrules>). The REST API for both is Get/List only (<https://learn.microsoft.com/rest/api/load-balancer/load-balancer-probes/get>, <https://learn.microsoft.com/rest/api/load-balancer/load-balancing-rules/list>). Nested `properties.probes` and `properties.loadBalancingRules` on the parent LB is the deployable form. Omitting `probe.id`, or pointing the probe at a different port than the rule backend, still fails the tests.
