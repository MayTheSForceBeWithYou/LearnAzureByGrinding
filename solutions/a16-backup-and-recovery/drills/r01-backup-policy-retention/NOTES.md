# Notes

**Why it is correct.** Child policy `policyName` on the given vault. AzureIaasVM V1 Daily, matching 02:00 UTC times, 30-day retention, instant 2.

**Numbers / SKUs.** Instant restore default 2, range 1–5 (Learn backup-azure-vms-automation, fetched 2026-12-01).

**Alternatives.** Another matching ISO time would work if both arrays use it; 02:00 UTC matches e01.

**The usual mistake.** Hard-coding the policy name instead of `policyName`, or a 7-day retention left from a default sample.
