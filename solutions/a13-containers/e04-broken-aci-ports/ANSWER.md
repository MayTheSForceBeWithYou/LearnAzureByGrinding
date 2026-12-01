# a13-e04-broken-aci-ports

## What was wrong
The container listed port **80** but the group's public IP listed port **8080**. Clients hitting the public IP on 8080 never reached the process listening on 80.

## Mechanism
A container group shares one external IP. External clients reach a container only when the port is on **both** the group's `ipAddress.ports` and the container's `ports`. A mismatch leaves the process unreachable even though the group has a public IP. Sources: <https://learn.microsoft.com/azure/container-instances/container-instances-container-groups> (Networking) and <https://learn.microsoft.com/azure/container-instances/container-instances-reference-yaml> (container `ports`).

## Which tool showed it
Pester `exposes group public IP port 80 to match the container port`. The starter compiled and was Security L1 clean; only the group IP port was wrong.
