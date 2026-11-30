# a11-e04-broken-health-probe

## What was wrong
The TCP health probe listened on **8443** while load-balancing rule `rule-https` forwarded to backend port **443**. Backends that listen on 443 never answered the probe, so every pool member was unhealthy and the rule never forwarded.

## Mechanism
A health probe must reach the application the rule forwards to. The probe protocol, port, and (for HTTP/HTTPS) path are what the platform uses to decide which backend pool members are healthy. A probe on a closed port marks the instance down; new inbound flows stop. Source: <https://learn.microsoft.com/azure/load-balancer/load-balancer-custom-probe-overview> (Probe configuration: "You must ensure that the virtual machine is also listening on this port").

## Which tool showed it
Pester `uses a probe port that matches the rule backend port 443`. The starter compiled and was Security L1 clean; only the probe port was wrong.
