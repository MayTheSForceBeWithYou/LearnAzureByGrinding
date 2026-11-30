# a11-e06-troubleshoot-public-load-balancer

Fixtures are constructed (all-zero subscription IDs). See `fixtures/NOTE.md`. Do not treat them as live `az` output. Troubleshoot: <https://learn.microsoft.com/azure/load-balancer/load-balancer-troubleshoot>. Components: <https://learn.microsoft.com/azure/load-balancer/components>.

## Health probe
The portal load-balancer **Health probes** blade lists protocol, port, and path. The constructed `fixtures/probes.json` shows probe `probe-http`: **Http**, port **8080**, path **`/healthz`**, interval 5 s, two probes. That port does **not** match the rule's backend port 80, so a live backend listening on 80 would look unhealthy. CLI: `az network lb probe list -g --lb-name`. Reference: <https://learn.microsoft.com/cli/azure/network/lb/probe#az-network-lb-probe-list>. The optional lab `up.bicep` probe is on port 80; this answer is the constructed fixture, not a live capture.

## Load balancing rule
The portal **Load balancing rules** blade lists frontend port, backend port, backend pool, and which probe the rule uses. The constructed `fixtures/rules.json` shows `rule-http`: TCP frontend **80** → backend **80**, pool **`bepool-app`**, probe **`probe-http`**, frontend `fe-public`. CLI: `az network lb rule list -g --lb-name`. Reference: <https://learn.microsoft.com/cli/azure/network/lb/rule#az-network-lb-rule-list>.

## Backend health
The portal **Backend health** / backend-pool blade names each member **Healthy** or **Unhealthy** from the probe. Unhealthy members get no new inbound flows; outbound is unaffected. Source: <https://learn.microsoft.com/azure/load-balancer/load-balancer-custom-probe-overview>. This repo has no live health capture; do not invent one.
