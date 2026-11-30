# Notes

**Why it is correct.** Probe port changed from **8443** to **443** so it matches `rule-https` `backendPort`. The Standard internal LB, 443 rule, pool, and frontend are unchanged.

**Numbers / SKUs.** TCP probe, interval 5 s, two probes. Rule frontend 443 → backend 443. Probe port and application port are not *required* to match, but they must reach a listener that reflects instance health; here the backends listen on 443. Source: <https://learn.microsoft.com/azure/load-balancer/load-balancer-custom-probe-overview>.

**Alternatives.** An HTTP probe on 443 `/healthz` would also work if the app returned 200 there. Do not add a second probe on 8443.

**The usual mistake.** Changing the rule backend port to 8443 (hides the defect by moving the listener) or deleting the probe.
