This folder is **constructed**, not a live capture.

- Subscription, resource-group, and resource IDs use the all-zero GUID `00000000-0000-0000-0000-000000000000`.
- `restore-points.json` imitates `az backup recoverypoint list` for VM `vm-a16e04` protected in Backup vault `rsv-a16e04-backup` (eastus, same region as the VM). One snapshot-tier (InstantRP) point and one vault-tier (HardenedRP) point.
- `replicated-item.json` imitates a Site Recovery replicated item for the same VM in a separate vault `rsv-a16e04-asr` (westus2): source region `eastus`, vault/target `westus2`, protection state Protected. The payload uses documented ReplicationProtectedItem properties only (no invented fields).
- No `az` command was run against Azure to produce these files.
