# Notes

**Why it is correct.** Graded artefact is ANSWER.md (EXPLAIN). `main.bicep` is a neighbour vault in westus2. Lab files are complete and byte-identical with the starter: vault in `targetLocation` (not overlaid by lab-up), optional B2s in source `location`, auto-shutdown.

**Numbers / SKUs.** ASR VM Replicated to Azure **$25.00/month** after 31 free days; Linux B2s **$0.0416/hour**; S4 LRS **$1.536/month**. Retail Prices API East US USD, 2026-12-01 19:20 UTC. Two active vCPUs minimum (support matrix, fetched 2026-12-01). Ubuntu 22.04 LTS is listed as supported.

**Alternatives.** Zonal DR (same region) would allow the vault in the source region; this exercise is cross-region A2A. An A2A sandbox module with exercises was not found this run; the default path is the intro training module (no lab units) plus the A2A tutorial.

**Teardown.** Cleanup test failover, disable replication, delete failed-over VMs, then delete the group the same day. If Backup items (including soft-deleted ones) exist on the vault, they may need to be handled or purged before the vault delete succeeds; Learn is inconsistent on whether soft-deleted items block it, so the README and `down.ps1` use neutral wording (SPEC 0.3.11) and you should check the delete result and run `lab-sweep.ps1`.

**The usual mistake.** Putting the vault in East US with the source VM, using B1s, leaving replication on overnight, or skipping test-failover cleanup.
