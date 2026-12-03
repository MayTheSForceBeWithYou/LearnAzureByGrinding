# Notes

**Why it is correct.** Graded artefact is ANSWER.md (CLI/PORTAL). `main.bicep` is a neighbour RSV. Lab files are the complete optional lab (byte-identical with the starter): vault LRS, soft delete Enabled/14, policy `pol-a16e05-vm`, optional B1s with auto-shutdown.

**Numbers / SKUs.** Azure VM Protected Instance **$10.00/month**; Standard LRS Data Stored **$0.0224/GB-month**; Linux B1s **$0.0104/hour**; S4 LRS Disk **$1.536/month**. Retail Prices API East US USD, 2026-12-01 19:20 UTC. Soft delete 14 days default, cannot disable in public regions (enhanced-soft-delete-about, fetched 2026-12-01).

**Alternatives.** Portal-only enable backup is valid; the CLI command is the one the README names. Restore disk then build a VM from the template is valid if Create a new VM is not used.

**Soft delete and teardown (review).** Soft delete is on by default in public regions, cannot be turned off, and keeps deleted items 14 days by default (14 to 180, first 14 days free). Learn is inconsistent on what that does to deleting the vault: `backup-azure-delete-vault` says a vault holding soft-deleted items cannot be deleted until they expire, while `backup-azure-enhanced-soft-delete-about` says such a vault can be deleted and moves to a soft-deleted state. Do not promise either outcome; plan for a delayed clean teardown and run `lab-sweep.ps1` afterwards. The README and `down.ps1` state the first reading flatly; that is a unit-file wording issue.

**Cost note for the optional lab (review).** Do not enable protection unless you will tear down the same day. Instant-restore snapshots of the VM are operational backups: they are not covered by the free 14 soft-delete days and keep billing as snapshot storage until deleted (soft-deleted operational backups are not cleaned automatically if the vault is also soft-deleted and must be deleted by hand). The protected-instance fee is monthly, prorated by day, never hourly, and the Retail API lists $10.00/month for the Azure VM meter (the official page also lists a 50 GB and under tier, so a 30 GB lab VM may bill less; not verified).

**The usual mistake.** Enabling protection in Bicep (starts the monthly meter on deploy), leaving protection on so the vault cannot be cleaned up promptly, or inventing CLI JSON.
