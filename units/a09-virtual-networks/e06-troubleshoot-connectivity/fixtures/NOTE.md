This folder is **constructed**, not a live capture.

- Subscription and resource IDs use the all-zero GUID `00000000-0000-0000-0000-000000000000`.
- `effective-route-table.json` imitates `az network nic show-effective-route-table` for tests.
- No `az` command was run against Azure to produce this file. Effective routes and next hop require a running VM.
