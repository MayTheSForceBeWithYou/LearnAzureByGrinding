# Notes

**Why it is correct.** Linux S1 plan, app, `staging` slot, and `slotConfigNames` listing `SLOT_ROLE` so that setting stays with the slot on a swap.

**Numbers / SKUs.** S1 Standard is the cheapest SKU that has staging slots (5 per app). Free/Shared/Basic have none. Lab `up.bicep` uses `uniqueString(resourceGroup().id)` so live names do not collide.

**Alternatives.** Premium or Isolated also allow slots. Sticky connection strings use `connectionStringNames` on the same config resource; this exercise grades app settings.

**The usual mistake.** Declaring the slot on F1/B1 (e04), or putting `SLOT_ROLE` only as an app setting without `slotConfigNames` so it is not sticky.
