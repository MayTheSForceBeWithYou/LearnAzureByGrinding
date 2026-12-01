This folder is **constructed**, not a live capture.

- Subscription, resource-group, and resource IDs use the all-zero GUID `00000000-0000-0000-0000-000000000000`.
- `vm-list.json` imitates `az vm list -g <rg> -o json` for the three VMs in `main.bicep`. Command reference: <https://learn.microsoft.com/cli/azure/vm#az-vm-list>.
- `availability-set.json` imitates `az vm availability-set show` for `avail-a12e05`. Command reference: <https://learn.microsoft.com/cli/azure/vm/availability-set#az-vm-availability-set-show>.
- No `az` command was run against Azure to produce these files. Live VMs are not required to answer.
