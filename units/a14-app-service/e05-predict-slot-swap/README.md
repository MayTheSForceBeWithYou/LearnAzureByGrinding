# a14-e05-predict-slot-swap `[PREDICT]` (S)

## Goal

Read `main.bicep` and the **constructed** fixtures. Production and staging both have app settings `FEATURE_FLAG`, `DB_HOST`, and `SLOT_ROLE`. Some are slot-sticky. Predict which values sit on each slot **after swapping staging into production**. Do not change `main.bicep`. Do not call Azure.

When you swap slots, **app settings follow the content** unless they are marked slot-specific (sticky). Sticky settings stay with the slot. Source: <https://learn.microsoft.com/azure/app-service/deploy-staging-slots> (Which settings are swapped: "App settings (can be configured to stick to a slot)").

## Topology in `main.bicep`

Linux S1 plan `asp-a14e05-web`, app `app-a14e05-web`, slot `staging`. `Microsoft.Web/sites/config` named `slotConfigNames` lists sticky names `DB_HOST` and `SLOT_ROLE`. `FEATURE_FLAG` is not in that list.

| Setting | Production value | Staging value | Sticky? |
|---|---|---|---|
| `FEATURE_FLAG` | `blue` | `green` | no |
| `DB_HOST` | `prod-sql` | `stage-sql` | yes |
| `SLOT_ROLE` | `production` | `staging` | yes |

The swap in this question is **staging → production** (production is the target).

## Fixtures

`fixtures/production-appsettings.json` and `fixtures/staging-appsettings.json` are constructed in the shape of `az webapp config appsettings list` (add `--slot staging` for the slot). Command reference: <https://learn.microsoft.com/cli/azure/webapp/config/appsettings#az-webapp-config-appsettings-list>. That CLI shape is `name` / `value` / `slotSetting` only (see `fixtures/NOTE.md`); there are no subscription IDs to zero. `slotSetting: true` is the CLI flag for a sticky setting.

For each heading, write the **value after the swap**. Under **Which settings follow the content** / **Which settings stay with the slot**, name the settings.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Do not invent extra CLI output. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## Production FEATURE_FLAG after swap`
- `## Production DB_HOST after swap`
- `## Production SLOT_ROLE after swap`
- `## Staging FEATURE_FLAG after swap`
- `## Staging DB_HOST after swap`
- `## Staging SLOT_ROLE after swap`
- `## Which settings follow the content`
- `## Which settings stay with the slot`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work (`ANSWER.md` headings). `verify-all.ps1` is the author tool; an untouched `[PREDICT]` starter is supposed to **pass** it (docs/AUTHORING-INFRA.md, section 7 "verify-all rules").
