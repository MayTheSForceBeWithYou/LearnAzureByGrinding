# Notes

**Why it is correct.** Learners without a domain stay on `*.azurewebsites.net`, practice an undelegated public zone `lagb-a14.net`, and use CLI for backup so the SAS never lands in git. Portal headings plus the CLI command shape are the graded artefact.

**Numbers / SKUs.** Azure DNS Public Zone **$0.50**/month (Retail 2026-12-01 03:39:42 UTC). Backup needs Basic+. F1 is enough for the default-host TLS check.

**Alternatives.** The live custom-domain path is e06 (`az104-lab.skopekreep.com`). Automatic backups need no storage account; this exercise grades **custom** backup because that is the SAS path the CLI exposes.

**The usual mistake.** Delegating `lagb-a14.net` at a registrar, committing a SAS, or putting skopekreep credentials in ANSWER.md.
