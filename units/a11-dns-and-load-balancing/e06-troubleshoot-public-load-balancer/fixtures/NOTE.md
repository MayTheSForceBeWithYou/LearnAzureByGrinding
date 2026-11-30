This folder is **constructed**, not a live capture.

- Subscription, resource-group, and resource IDs use the all-zero GUID `00000000-0000-0000-0000-000000000000`.
- `lb-show.json` imitates `az network lb show` for a Standard public load balancer.
- `probes.json` imitates `az network lb probe list`. The constructed probe listens on port 8080 while the rule's backend port is 80.
- `rules.json` imitates `az network lb rule list` (frontend 80 → backend 80).
- No `az` command was run against Azure to produce these files. Live troubleshooting uses the A11 e06 lab.
