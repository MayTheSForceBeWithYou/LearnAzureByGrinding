# Notes

**Why it is correct.** Learn: non-sticky app settings swap with the content; sticky (slot-specific) settings stay on the slot. `FEATURE_FLAG` is not in `slotConfigNames`. `DB_HOST` and `SLOT_ROLE` are.

**Numbers / SKUs.** S1 is required for the slot in `main.bicep` (neighbour only). The prediction does not deploy.

**Alternatives.** Connection strings have the same sticky/non-sticky split via `connectionStringNames`. Handler mappings, public certificates, and WebJobs always swap; this exercise grades app settings.

**The usual mistake.** Swapping sticky values as if they followed the content, or treating `SLOT_ROLE` as a blue/green flag (it is sticky by design so each slot keeps its role name).
