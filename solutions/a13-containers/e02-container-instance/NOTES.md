# Notes

**Why it is correct.** Linux group `aci-a13e02-*`, image `mcr.microsoft.com/azuredocs/aci-helloworld`, 1 vCPU and 1.5 GB, public TCP 80 on both the group IP and the container, `restartPolicy: OnFailure`. Learn's CLI quickstart uses `--cpu 1 --memory 1.5`. Sources: <https://learn.microsoft.com/azure/container-instances/container-instances-quickstart>, <https://learn.microsoft.com/azure/container-instances/container-instances-container-groups> (Networking: port on both the IP and the container), <https://learn.microsoft.com/azure/container-instances/container-instances-restart-policy>.

**Numbers / SKUs.** 1 vCPU, 1.5 GB, port 80. API `Microsoft.ContainerInstance/containerGroups@2023-05-01` (still listed; compiles under Bicep 0.49.2). Memory is `json('1.5')` because a bare `1.5` is property access on `1`. East US Standard Linux **$0.0405 / vCPU-hour + $0.00445 / GB-hour** (Retail Prices API; SPEC 10.7).

**Alternatives.** `Always` is the default restart policy; this exercise grades `OnFailure`. A private IP needs a VNet; this exercise grades public.

**The usual mistake.** Opening 80 only on the container and not on `ipAddress.ports`, requesting 1 GB instead of 1.5, or writing a bare `1.5`.
