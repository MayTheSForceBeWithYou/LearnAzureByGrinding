This folder is **constructed**, not a live capture.

- Subscription, resource-group, principal, role-assignment, and resource IDs use the all-zero GUID form `00000000-0000-0000-0000-000000000000` with a distinct last block per object.
- `scenarios.json` imitates slices of `az role assignment list`, `az storage account show --query networkRuleSet` (CLI property; ARM uses `networkAcls`), `az network nsg show`, `az vm get-instance-view` power-state statuses, and vault resource types.
- Names such as `lagb-pat`, `lagbstora17e03`, and `vm-a17e03-web` are obviously fake.
- No `az` command was run against Azure to produce these files.
