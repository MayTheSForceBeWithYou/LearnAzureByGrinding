# a16-e06-site-recovery-failover

No live replication. Default path is EXPLAIN plus Microsoft Learn.

## Vault region versus source region
The Recovery Services vault is **not** in the source VM region. This neighbour and the optional lab put the vault in **westus2** and the source VM (if deployed) in `.lab-env.json` location (East US). Target location should match the vault region. Sources: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-tutorial-enable-replication>, <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-how-to-enable-replication>.

## Cache storage region
Cache storage is in the **source** region. Disk writes go to that account before they replicate to the target. Source: the how-to page (cache storage). The lab does not declare a cache account; create it in the source region in the portal if you opt into the live lab.

## Failover is not automatic
Failover is not automatic. Start it in the portal or with PowerShell. Source: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-common-questions>.

## Test failover versus planned failover
A **test failover** is a drill: it does not stop replication and does not replace production. Clean up the test VMs (`Cleanup test failover`). Source: <https://learn.microsoft.com/azure/site-recovery/site-recovery-test-failover-to-azure>. A real **Failover** creates the VM in the target region from a recovery point; commit finishes it and deletes remaining recovery points. Source: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-tutorial-failover-failback>.

## Reprotect and failback
After failover the target-region VM starts **unprotected**. Reprotect so it replicates back to the primary region, then fail over back. The **source-region VM must be shut down** before failback. Sources: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-how-to-reprotect>, <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-tutorial-failback>.

## Cost of leaving replication on
ASR Azure VM instance fee is free for the first **31 days**, then **$25.00/month** (Retail Prices API East US USD, 2026-12-01 19:20 UTC, meter `VM Replicated to Azure`; 31-day trial from SPEC 10.7 and <https://azure.microsoft.com/pricing/details/site-recovery/>). Storage, egress, and failover/test-failover **compute still bill during those 31 days**. Leave replication on past day 31 and the instance fee starts. Tear down the same day. Optional source VM is `Standard_B2s` (2 vCPU) because ASR needs at least two active vCPUs (`Standard_B1s` is ineligible). Source: <https://learn.microsoft.com/azure/site-recovery/azure-to-azure-support-matrix>.
