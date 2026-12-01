# A16: Backup and Site Recovery

## Advance organizer

You have compute and storage worth protecting. This unit teaches Azure Backup vault kinds, backup policies, backup and restore operations, backup reports and alerts, and Azure Site Recovery (ASR) enough to explain (or optionally rehearse) Azure-to-Azure replication and failover. After this unit you can declare both vault kinds and a policy in Bicep, state how protected-instance fees bill, and tear vaults down only after soft-delete constraints are handled.

You must already know: **A00**, **A01**, **A02**, **A12** (or another cheap protectable resource), and **A15** enough to read backup alerts and reports.

After this unit you can:
- Declare a Recovery Services vault and an Azure Backup vault in Bicep
- Create and configure a backup policy without copying exercise retention numbers
- Explain backup versus restore operations and where reports/alerts live
- Explain ASR replication and failover, including the 31-day free instance window
- Name how soft delete delays vault cleanup, and why Learn's pages disagree on whether a vault with soft-deleted items can be deleted
- Leave no vault, protected instance, or replication behind overnight

## Foundations

### Two vault kinds

AZ-104 asks for both vault types. A **Recovery Services vault**: "A Recovery Services vault is a storage entity in Azure that houses data. The data is typically copies of data or configuration information for virtual machines (VMs), workloads, servers, or workstations." You use it for IaaS VMs and several classic workloads; it also hosts Site Recovery configuration for many scenarios. Source: <https://learn.microsoft.com/azure/backup/backup-azure-recovery-services-vault-overview>.

A **Backup vault**: "A Backup vault is a storage entity in Azure that houses backup data for certain newer workloads that Azure Backup supports." Source: <https://learn.microsoft.com/azure/backup/backup-vault-overview>. Examples on that page include Azure Blob and Azure Database for PostgreSQL; newer Data Protection workloads use this vault kind. Pick the vault kind the workload's Learn page names—do not assume one vault covers every datasource.

```bicep
param location string = resourceGroup().location
// Teaching names/values differ from the exercise; pass SKU, identity, and store settings as params.
param rsvSkuName string
param rsvSkuTier string
param backupVaultRedundancy string
param backupVaultIdentityType string
param backupDatastoreType string

resource rsv 'Microsoft.RecoveryServices/vaults@2024-04-01' = {
  name: 'lagb-rsv-teachx'
  location: location
  sku: {
    name: rsvSkuName
    tier: rsvSkuTier
  }
  properties: {
    publicNetworkAccess: 'Enabled'
  }
}

resource bv 'Microsoft.DataProtection/backupVaults@2024-04-01' = {
  name: 'lagb-bv-teachx'
  location: location
  identity: {
    type: backupVaultIdentityType
  }
  properties: {
    storageSettings: [
      {
        datastoreType: backupDatastoreType
        type: backupVaultRedundancy
      }
    ]
  }
}
```

RSV SKU name/tier and Backup vault identity/datastore/redundancy are parameters so this snippet does not hard-code exercise values. Recovery Services vaults use the `backupconfig` child; Backup vaults use `properties.securitySettings.softDeleteSettings`. See the enhanced soft-delete page for what public regions enforce.

### Backup policy, backup, restore, reports

A **backup policy** sets schedule and retention for protected items associated with a vault. Policy JSON shapes differ between Recovery Services (classic VM policy) and Backup vault (Data Protection policy); declare the type the exercise names. Numeric retention and schedule fields have documented ranges on the workload's Learn and REST pages—stay inside those ranges. **Backup** creates recovery points; **restore** materializes data from a recovery point to an original or alternate location. Those operations are portal/CLI (and optional `[LAB]`) in this unit—Bicep still owns vaults and policies.

Backup **reports and alerts** surface job success/failure and health. Recovery Services overview: "Monitoring your asset helps you to get a transparent view of your Azure Backup and Azure Site Recovery jobs, get notification of an undesirable event with alerts, monitor metrics and health, and track your historical data with reports." Source: <https://learn.microsoft.com/azure/backup/backup-azure-recovery-services-vault-overview>. Read them in the portal or CLI; do not invent job output.

### Cost: protected instances are monthly

Azure Backup bills a **protected instance** fee plus backup storage. Pricing FAQ: "Protected instances: This is the primary billing unit for Azure Backup. Customers pay for the number of instances that are protected with the Azure backup service" And: "An instance is protected once you configure a backup policy for the computer, server, or database, and create a backup copy of the data." Source: <https://azure.microsoft.com/pricing/details/backup/>. Tables on that page price **"Azure Backup price per month"** / **"Protected instance price per month"** — not per hour. Same FAQ on mid-month start: "No, usage is prorated based on the number of days in a month that an instance has been protected."

**Cost (SPEC 10.7 East US):** Retail API listed a single **Azure VM Protected Instance** meter at **$10.00/month**; LRS backup storage **$0.0224/GB-month**. Billed at a monthly rate, prorated by day, never hourly. A short lab is billed at least a day's proration, and up to ~$10 if left on for the month. Always `lab-down` and follow soft-delete constraints. Cite also [Backup pricing](https://azure.microsoft.com/pricing/details/backup/).

### Soft delete and vault deletion

Soft delete is secure-by-default in public regions for both vault kinds and cannot be turned off in the portal. Retention is 14 days by default and can be extended to 180; the first 14 days are free and any extra days are billed. Deleted items stay recoverable until the retention in force at deletion expires. Deleting a vault that holds soft-deleted items moves the vault into a soft-deleted state (and its name can be reused), while the delete-vault page still lists soft-deleted items as a blocker; either way, plan for delayed, not instant, cleanup. Sources: <https://learn.microsoft.com/azure/backup/backup-azure-enhanced-soft-delete-about>, and the older FAQ still useful for undelete/restore wording: <https://learn.microsoft.com/azure/backup/soft-delete-azure-backup-faq>. Recovery Services vaults use the `backupconfig` child; Backup vaults use `properties.securitySettings.softDeleteSettings`.

Delete-vault Learn page still lists soft-deleted items among blockers. Source: <https://learn.microsoft.com/azure/backup/backup-azure-delete-vault>. Soft delete means **cleanup is delayed, not instant**—follow `lab-down` warnings (SPEC 10.7).

### Azure Site Recovery

"Azure Site Recovery (ASR) provides infrastructure resiliency for your business-critical workloads by providing continuous replication, failover, and recovery capabilities." "Site Recovery replicates workloads running on physical and virtual machines (VMs) from a primary site to a secondary location. When an outage occurs at your primary site, you fail over to a secondary location, and access apps from there." Source: <https://learn.microsoft.com/azure/site-recovery/site-recovery-overview>. Azure-to-Azure is the course scenario: replicate a VM to a secondary (target) region, optional test failover, then tear replication down.

**Cost (SPEC 10.7):** ASR instance **$25.00/month** after the **first 31 days free** per protected instance. Pricing page: "Azure Site Recovery is billed based on number of instances protected. Every instance that is protected with Azure Site Recovery is free for the first 31 days, as noted below." FAQ on that page: "Yes, even though Azure Site Recovery is free during the first 31 days of a protected instance, you might incur charges for Azure Storage, storage transactions, and data transfer. A recovered virtual machine might also incur Azure compute charges." Source: <https://azure.microsoft.com/pricing/details/site-recovery/>. Leaving replication past day 31 adds **$25/month** per VM; failover creates target compute you must delete. Default path: `[EXPLAIN]` plus a Microsoft Learn sandbox; live ASR is opt-in same-day `[LAB]` with `up.bicep` / `lab-up` / `lab-down`.

## Worked example: Soft-deleted item still blocks the vault

You protect a small lab VM to `lagb-rsv-teachx`, finish the restore drill, stop backup with delete data, then immediately try `lab-down` to remove the vault. Delete fails while the item sits in soft delete.

Learn enhanced soft delete: soft delete is enforced in public regions and cannot be turned off in the portal; deleted items stay recoverable until the retention in force at deletion expires. Deleting a vault that holds soft-deleted items moves the vault into a soft-deleted state (name reusable), while the delete-vault page still lists soft-deleted items as a blocker—plan for delayed cleanup either way. Recovery Services vaults use the `backupconfig` child; Backup vaults use `properties.securitySettings.softDeleteSettings`. Protected-instance fees are billed at a monthly rate, prorated by day, never hourly—a short lab is billed at least a day's proration, and up to ~$10 if left on for the month (Backup pricing FAQ; SPEC 10.7).

**The plausible wrong reading.** You might expect "delete vault" to be as final as deleting a resource group of VMs, and that a two-hour lab cannot produce a billed line item. Soft delete delays cleanup (Learn pages disagree on whether the vault is blocked or soft-deleted); the protected-instance meter is monthly (prorated by day), not hourly.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| Recovery Services vault vs Backup vault | RSV: VMs and classic workloads (+ ASR config). Backup vault: newer Data Protection workloads (Blob, PostgreSQL, and peers). |
| Backup vs Site Recovery | Backup stores recovery points for restore. ASR continuously replicates for failover to another region. |
| Protected instance fee vs storage | Instance fee is monthly (prorated by day) per protected item. Storage is per GB-month of backup data. |
| Soft delete vs policy retention | Soft delete is a post-delete recoverability window (default 14 days, extendable; Learn enhanced soft delete). Policy retention is how long recovery points live while protected. |
| ASR free days vs free lab | First 31 days waive the ASR **instance** fee only; storage, egress, and failover compute still bill. |
| Test failover vs production failover | Test failover validates without breaking replication; production failover changes where the workload runs. |

## Official docs

These are reference, not the reading. The lesson is the reading; the links are where you go to confirm or go deeper.

- [Recovery Services vault overview](https://learn.microsoft.com/azure/backup/backup-azure-recovery-services-vault-overview)
- [Backup vault overview](https://learn.microsoft.com/azure/backup/backup-vault-overview)
- [Enhanced soft delete (secure by default)](https://learn.microsoft.com/azure/backup/backup-azure-enhanced-soft-delete-about)
- [Soft delete FAQ](https://learn.microsoft.com/azure/backup/soft-delete-azure-backup-faq)
- [Delete a Recovery Services vault](https://learn.microsoft.com/azure/backup/backup-azure-delete-vault)
- [Azure Site Recovery overview](https://learn.microsoft.com/azure/site-recovery/site-recovery-overview)
- [Backup pricing](https://azure.microsoft.com/pricing/details/backup/)
- [Site Recovery pricing](https://azure.microsoft.com/pricing/details/site-recovery/)

## Check yourself

1. **Is the Azure Backup protected-instance fee an hourly meter you can avoid by deleting the VM after two hours?**
2. **Can you delete a Recovery Services vault while it still holds soft-deleted backup items?**
3. **During ASR's first 31 days, are storage, egress, and failover compute also waived?**
4. **Do Azure Blob vaulted backups use a Recovery Services vault or a Backup vault?**
5. **After day 31, what monthly ASR instance fee does SPEC 10.7 list if protection stays on?**

<details>
<summary>Answers</summary>

1. No. Billed at a monthly rate, prorated by day, never hourly; a short lab is billed at least a day's proration, and up to ~$10 if left on for the month (Backup pricing FAQ; SPEC 10.7).
2. Not cleanly. Learn is inconsistent: the delete-vault page lists soft-deleted items as a blocker, and the enhanced soft-delete page says the vault moves to a soft-deleted state. Plan on delayed cleanup either way.
3. No. Site Recovery pricing FAQ: storage, transactions, data transfer, and recovered VM compute can still bill during the free instance window.
4. Backup vault. Learn Backup vault overview lists Azure Blob among newer workloads.
5. $25.00 per protected instance per month (SPEC 10.7; Site Recovery pricing).

</details>

## Takeaways

- Declare the vault kind the workload requires; RSV and Backup vault are not interchangeable.
- Protected-instance fees are billed at a monthly rate, prorated by day, never hourly—a short lab is at least a day's proration.
- Soft delete is secure-by-default in public regions for both vault kinds and cannot be turned off in the portal; deleting a vault with soft-deleted items yields delayed cleanup (soft-deleted vault and/or delete-vault blockers—Learn pages disagree on the exact path).
- ASR instance fee is free 31 days, then $25/month; storage, egress, and failover compute bill inside the free window too.
- Default ASR path is explain/sandbox; live replication is same-day opt-in only—never leave protection or replication overnight.

## Exercises

Exercises in this unit:

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-vaults-and-policy | WRITE | S | Recovery Services vault, Backup vault, and a backup policy |
| 2 | e02-modify-retention-and-schedule | MODIFY | S | Change policy retention and schedule |
| 3 | e03-broken-policy-schedule | BUG | S | Policy schedule that cannot work as written |
| 4 | e04-predict-restore-and-failover | PREDICT | S | Restore vs ASR failover outcome |
| 5 | e05-backup-and-restore-vm | CLI, PORTAL, LAB | M | Backup and restore a cheap protected resource |
| 6 | e06-site-recovery-failover | EXPLAIN, LAB | M | ASR configuration and failover (opt-in same-day lab) |

## Drills

| # | Folder | Skill |
|---|--------|-------|
| 1 | r01-backup-policy-retention | Set backup policy retention fields |
| 2 | r02-vault-soft-delete-setting | Configure vault soft-delete setting |
