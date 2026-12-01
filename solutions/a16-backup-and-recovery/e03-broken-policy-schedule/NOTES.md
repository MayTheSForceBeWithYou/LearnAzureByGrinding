# Notes

**Why it is correct.** Instant restore set to **2** (inside 1–5). Everything else in the starter stays.

**Numbers / SKUs.** Learn backup-azure-vms-automation (fetched 2026-12-01): default 2, min 1, max 5 for Standard; weekly locked at 5. Enhanced V2 is a different `policyType` and is not this exercise.

**Alternatives.** 1 or 5 would also pass Pester. 7 is the advertised defect.

**The usual mistake.** Switching to `policyType: 'V2'` to make 7 valid, or changing the Daily schedule that was not the defect.
