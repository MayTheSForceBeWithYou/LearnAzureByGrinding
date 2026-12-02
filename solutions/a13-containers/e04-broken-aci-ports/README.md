# a13-e04-broken-aci-ports `[BUG]` (S)

## Goal

The container group publishes public TCP **8080** while the container listens on **80**. Fix the group's public IP port so it matches the container port **80**, and explain the defect in `ANSWER.md`.

## Constraints

- Keep the Linux public container group named `aci-a13e04-${uniqueString(resourceGroup().id)}` (prefix `aci-a13e04-`; not a static name) and a container that lists port **80**.
- The group's `ipAddress.ports` must include **80** and must not include **8080**. Every group IP port must also appear on the container.
- External clients reach a container only when the port is on **both** the group IP and the container. Source: <https://learn.microsoft.com/azure/container-instances/container-instances-container-groups> (Networking) and <https://learn.microsoft.com/azure/container-instances/container-instances-reference-yaml> (container `ports`: "must also be set in group ipAddress property").
- Graded in Pester. Do not add a PSRule suppression.
- `ANSWER.md` uses the headings below.

Required `ANSWER.md` headings (exact lines):

- `## What was wrong`
- `## Mechanism`
- `## Which tool showed it`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
