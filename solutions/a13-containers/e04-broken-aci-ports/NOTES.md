# Notes

**Why it is correct.** Group public IP port is 80, matching the container port 80. External reachability requires both. Sources: <https://learn.microsoft.com/azure/container-instances/container-instances-container-groups> and <https://learn.microsoft.com/azure/container-instances/container-instances-reference-yaml>.

**Numbers / SKUs.** Group name `aci-a13e04-${uniqueString(resourceGroup().id)}` (unchanged from the starter; a static name would collide across students). Port 80 on both the group and the container. 1 vCPU / 1 GB requests (not the e02 1.5 GB shape).

**Alternatives.** Opening both 80 and 8080 on the group still fails the test: 8080 must be gone, and every group IP port must exist on the container.

**The usual mistake.** Changing the container port to 8080 instead of the group IP port to 80. The helloworld image listens on 80.
