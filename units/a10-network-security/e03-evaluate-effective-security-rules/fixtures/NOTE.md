This folder is **constructed**, not a live capture.

- Subscription and resource IDs use the all-zero GUID `00000000-0000-0000-0000-000000000000`.
- `effective-nsg.json` imitates `az network nic list-effective-nsg` for tests.
- No `az` command was run against Azure to produce this file. Effective NSGs and IP flow verify require a running VM.
