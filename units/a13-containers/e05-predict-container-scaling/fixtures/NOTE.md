This folder is **constructed**, not a live capture.

- Subscription, resource-group, and resource IDs use the all-zero GUID `00000000-0000-0000-0000-000000000000`.
- `container-apps.json` imitates `az containerapp show` for `ca-a13e05-web`, `ca-a13e05-api`, and `ca-a13e05-worker` as defined in `main.bicep`. Command reference: <https://learn.microsoft.com/cli/azure/containerapp#az-containerapp-show>.
- No `az` command was run against Azure to produce these files. Live replica counts are not required to answer.
