This folder is **constructed**, not a live capture.

- These files are constructed app-settings lists. They have no subscription, resource-group, or resource IDs: `az webapp config appsettings list` returns `name` / `value` / `slotSetting` only. All-zero GUIDs are not used because that shape has nowhere to put them.
- `production-appsettings.json` imitates `az webapp config appsettings list` for the production slot of `app-a14e05-web`.
- `staging-appsettings.json` imitates `az webapp config appsettings list --slot staging` for the same app.
- `slotSetting: true` means the setting is sticky (stays with the slot on a swap).
- No `az` command was run against Azure to produce these files.
