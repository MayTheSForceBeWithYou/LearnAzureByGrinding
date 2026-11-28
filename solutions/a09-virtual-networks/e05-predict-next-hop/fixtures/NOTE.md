This folder is **constructed**, not a live capture.

- Subscription, resource-group, and resource IDs use the all-zero GUID `00000000-0000-0000-0000-000000000000`.
- `effective-route-table.json` imitates `az network nic show-effective-route-table` output for a made-up NIC.
- `peering-list.json` imitates `az network vnet peering list` with `peeringState: Initiated` on one side.
- No `az` command was run against Azure to produce these files.
