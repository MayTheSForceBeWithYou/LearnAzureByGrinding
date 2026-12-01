# Notes

**Why it is correct.** Graded artefact is ANSWER.md (CLI/PORTAL). `main.bicep` is a neighbour RSV. Lab files are the complete optional lab (byte-identical with the starter): vault LRS, soft delete Enabled/14, policy `pol-a16e05-vm`, optional B1s with auto-shutdown.

**Numbers / SKUs.** Azure VM Protected Instance **$10.00/month**; Standard LRS Data Stored **$0.0224/GB-month**; Linux B1s **$0.0104/hour**; S4 LRS Disk **$1.536/month**. Retail Prices API East US USD, 2026-12-01 19:20 UTC. Soft delete 14 days default, cannot disable in public regions (enhanced-soft-delete-about, fetched 2026-12-01).

**Alternatives.** Portal-only enable backup is valid; the CLI command is the one the README names. Restore disk then build a VM from the template is valid if Create a new VM is not used.

**The usual mistake.** Enabling protection in Bicep (starts the monthly meter on deploy), leaving the vault with backup items so `lab-down` cannot delete the group, or inventing CLI JSON.
