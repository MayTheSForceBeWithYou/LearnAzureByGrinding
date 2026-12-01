# Notes

**Why it is correct.** Entra work is pinned to `expectedEntraTenantId`; everything else uses the personal subscription. The constructed `az account show` fixtures show the refusal without a live login. Path B is the SPEC A17 fallback (Learn sandbox + EXPLAIN) when the test tenant is gone.

**Numbers / SKUs.** No SKU. Constructed pins: Entra `…000aa`, personal tenant `…000bb`, personal subscription `…000cc`.

**Alternatives.** Live `Assert-LabContext -Scope Entra` is A05's CLI path; this exercise grades ANSWER.md and does not call Azure.

**The usual mistake.** Doing Entra review in the personal Default Directory (or a work tenant), or creating billable resources during the portal review.
