This folder is **constructed**, not a live capture.

- Subscription, resource-group, and resource IDs use the all-zero GUID `00000000-0000-0000-0000-000000000000`.
- `vnet-links.json` imitates `az network private-dns link vnet list` for the two private zones in `main.bicep`.
- `record-sets.json` imitates `az network private-dns record-set list` for `api01` and `sql01`.
- No `az` command was run against Azure to produce these files. Private DNS resolution from a VM is not required to answer.
