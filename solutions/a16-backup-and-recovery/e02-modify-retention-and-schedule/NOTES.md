# Notes

**Why it is correct.** The vault stays `rsv-a16e02-vault`. Policy `pol-a16e02-vm` stays AzureIaasVM V1 Daily UTC with instant restore 2. Schedule and retention times move from 22:00 UTC to **02:00 UTC** (`2025-01-01T02:00:00Z` on both arrays). Daily retention moves from 7 to **30** days.

**Numbers / SKUs.** Instant restore default 2, range 1–5 for Standard V1 (Learn backup-azure-vms-automation, fetched 2026-12-01). The ISO date is the daily clock, not a one-off run.

**Alternatives.** Weekly schedule would force instant restore to 5 and would fail the Daily assertions. Enhanced V2 is out of scope here.

**The usual mistake.** Changing only `scheduleRunTimes` and leaving `retentionTimes` at 22:00, or bumping instant restore when the tests keep it at 2.
