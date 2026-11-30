# Notes

**Why it is correct.** Standard Regional internal LB `lbi-a11e03-app`: frontend private IP `10.11.1.10` on subnet `app` (`10.11.1.0/24`, contains that address), no public IP on the frontend, pool `bepool-app`, TCP probe port **8080**, rule TCP **8080 → 8080** that uses that probe and pool. Empty NSG on the subnet. `tags: tags`. Sources: <https://learn.microsoft.com/azure/load-balancer/load-balancer-overview>, <https://learn.microsoft.com/azure/load-balancer/components>, <https://learn.microsoft.com/azure/templates/microsoft.network/loadbalancers>.

**Numbers / SKUs.** SKU **Standard** (Basic retired 30 September 2025). Probe `intervalInSeconds: 5`, `numberOfProbes: 2`. Rule idle timeout 4 minutes. Frontend `privateIPAllocationMethod: Static`.

**Alternatives.** A public LB frontends a Standard public IP instead of a subnet private IP. HTTP/HTTPS probes are valid when the app answers on a path; this exercise grades TCP 8080.

**The usual mistake.** Putting a public IP on the frontend, using `${lb.id}` inside the `lb` resource (BCP079), or aiming the probe at a port the backends do not listen on (e04). **Default outbound access:** an internal Standard LB does not give VMs internet egress. VMs without a public IP, NAT gateway, or Standard public-LB outbound rules rely on default outbound access, which is being retired (new VNets default to private subnets after the API released after 31 March 2026). Source: <https://learn.microsoft.com/azure/virtual-network/ip-services/default-outbound-access>. This file does not deploy VMs.
