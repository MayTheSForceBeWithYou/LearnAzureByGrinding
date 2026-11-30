# a11-e03-internal-load-balancer `[WRITE]` (M)

## Goal

Write a Standard **internal** load balancer `lbi-a11e03-*` with private frontend `10.11.1.10` in a subnet, backend pool `bepool-app`, and a TCP probe and rule on port **8080**.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

Offline Bicep only. There is no live lab for this exercise.

## Constraints

- One `Microsoft.Network/loadBalancers` whose name starts with `lbi-a11e03-`, SKU **Standard**.
- Frontend is **internal**: private IP `10.11.1.10` on a subnet, no public IP on the frontend.
- Backend pool named `bepool-app`.
- TCP probe on port **8080** and a load-balancing rule TCP **8080 → 8080** that uses that probe and pool.
- A `Microsoft.Network/virtualNetworks` that contains the frontend subnet (the subnet prefix must include `10.11.1.10`).
- Location comes from `location`. Apply `tags: tags` (course set: `course`, `unit`, `exercise`, `expires`, `owner`).
- Do not add a PSRule suppression.

Internal vs public: an internal LB has no public IP on the frontend; a public LB frontends a Standard public IP. Source: <https://learn.microsoft.com/azure/load-balancer/load-balancer-overview>. Template: <https://learn.microsoft.com/azure/templates/microsoft.network/loadbalancers>.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

VNet with a subnet that contains `10.11.1.10` (for example `10.11.1.0/24`). Load balancer `Microsoft.Network/loadBalancers@2024-05-01`, `sku.name: Standard`, name `lbi-a11e03-*`, frontend `privateIPAddress: '10.11.1.10'` and a subnet id, pool `bepool-app`, TCP probe port 8080, rule frontendPort 8080 / backendPort 8080. Inside the same LB resource, point the rule at the frontend, pool, and probe with `resourceId(...)` (BCP079: do not use `${lb.id}` inside the `lb` resource). `tags: tags`.

</details>
