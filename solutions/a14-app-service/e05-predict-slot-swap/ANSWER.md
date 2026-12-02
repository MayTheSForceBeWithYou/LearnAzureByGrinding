# a14-e05-predict-slot-swap

Fixtures are constructed in the `az webapp config appsettings list` shape (`name` / `value` / `slotSetting`; no subscription IDs). See `fixtures/NOTE.md`. Swap: **app settings follow the content** unless they are slot-specific (sticky). Sticky settings stay with the slot. Source: <https://learn.microsoft.com/azure/app-service/deploy-staging-slots> (Which settings are swapped: "App settings (can be configured to stick to a slot)"). `slotConfigNames` lists `DB_HOST` and `SLOT_ROLE`. `FEATURE_FLAG` is not in that list.

The swap is staging into production.

## Production FEATURE_FLAG after swap
`green`. Not sticky, so the value that lived on staging content moves to the production slot.

## Production DB_HOST after swap
`prod-sql`. Sticky (`slotSetting: true` / listed in `slotConfigNames`), so it stays with the production slot.

## Production SLOT_ROLE after swap
`production`. Sticky, so it stays with the production slot.

## Staging FEATURE_FLAG after swap
`blue`. Not sticky, so the value that lived on production content moves to the staging slot.

## Staging DB_HOST after swap
`stage-sql`. Sticky, so it stays with the staging slot.

## Staging SLOT_ROLE after swap
`staging`. Sticky, so it stays with the staging slot.

## Which settings follow the content
`FEATURE_FLAG` only. After the swap it is `green` on production and `blue` on staging.

## Which settings stay with the slot
`DB_HOST` and `SLOT_ROLE`. Production keeps `prod-sql` / `production`. Staging keeps `stage-sql` / `staging`.
