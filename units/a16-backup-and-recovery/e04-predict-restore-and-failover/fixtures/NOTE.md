This folder is **constructed**, not a live capture.

- Subscription, resource-group, and resource IDs use the all-zero GUID `00000000-0000-0000-0000-000000000000`.
- `restore-points.json` imitates `az backup recoverypoint list` for VM `vm-a16e04` protected in vault `rsv-a16e04-vault`. One snapshot-tier (InstantRP) point and one vault-tier (HardenedRP) point.
- `replicated-item.json` imitates a Site Recovery replicated item for the same VM: source region `eastus`, vault/target `westus2`, protection state Protected.
- No `az` command was run against Azure to produce these files.
