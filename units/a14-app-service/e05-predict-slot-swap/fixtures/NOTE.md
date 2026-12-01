This folder is **constructed**, not a live capture.

- Subscription, resource-group, and resource IDs use the all-zero GUID `00000000-0000-0000-0000-000000000000`.
- `production-appsettings.json` imitates `az webapp config appsettings list` for the production slot of `app-a14e05-web`.
- `staging-appsettings.json` imitates `az webapp config appsettings list --slot staging` for the same app.
- `slotSetting: true` means the setting is sticky (stays with the slot on a swap).
- No `az` command was run against Azure to produce these files.
