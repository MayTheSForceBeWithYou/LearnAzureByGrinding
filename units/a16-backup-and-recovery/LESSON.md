# A16: Backup and Site Recovery

<!-- Line-count note: A16 is on the SPEC 7.1 exception list (may go to 450 lines). Target here stays under the default 300. -->

## Advance organizer

You have compute and storage worth protecting. This unit teaches Azure Backup vault kinds, backup policies, backup and restore operations, backup reports and alerts, and Azure Site Recovery (ASR) enough to explain (or optionally rehearse) Azure-to-Azure replication and failover. After this unit you can declare both vault kinds and a policy in Bicep, state why protected-instance fees are monthly, and tear vaults down only after soft-delete purge warnings are handled.

You must already know: **A00**, **A01**, **A02**, **A12** (or another cheap protectable resource), and **A15** enough to read backup alerts and reports.

After this unit you can:
- Declare a Recovery Services vault and an Azure Backup vault in Bicep
- Create and configure a backup policy without copying exercise retention numbers
- Explain backup versus restore operations and where reports/alerts live
- Explain ASR replication and failover, including the 31-day free instance window
- Name soft-delete behavior that blocks vault deletion and keeps names reserved
- Leave no vault, protected instance, or replication behind overnight

## Foundations

### Two vault kinds

AZ-104 asks for both vault types. A **Recovery Services vault** "is a storage entity in Azure that houses data. The data is typically copies of data or configuration information for virtual machines (VMs), workloads, servers, or workstations." You use it for IaaS VMs and several classic workloads; it also hosts Site Recovery configuration for many scenarios. Source: <https://learn.microsoft.com/azure/backup/backup-azure-recovery-services-vault-overview>.

A **Backup vault** "is a storage entity in Azure that houses backup data for certain newer workloads that Azure Backup supports." Source: <https://learn.microsoft.com/azure/backup/backup-vault-overview>. Examples on that page include Azure Blob and Azure Database for PostgreSQL; newer Data Protection workloads use this vault kind. Pick the vault kind the workload's Learn page names—do not assume one vault covers every datasource.

```bicep
param location string = resourceGroup().location
// Placeholders only — vault names and Backup vault redundancy come from the exercise.
param backupVaultRedundancy string

resource rsv 'Microsoft.RecoveryServices/vaults@2024-04-01' = {
  name: 'lagb-rsv-monkdemo'
  location: location
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
  properties: {
    publicNetworkAccess: 'Enabled'
  }
}

resource bv 'Microsoft.DataProtection/backupVaults@2024-04-01' = {
  name: 'lagb-bv-monkdemo'
  location: location
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    storageSettings: [
      {
        datastoreType: 'VaultStore'
        type: backupVaultRedundancy
      }
    ]
  }
}
```

API versions verified with `bicep build` 0.49.2 (types present; zero warnings). RSV `RS0`/`Standard` is the vault resource shape Azure exposes; Backup vault redundancy is parameterized so the lesson does not freeze Jack's exercise value. Names are lesson-demo shapes only (not `a16` / `c3e01` suffixes).

### Backup policy, backup, restore, reports

A **backup policy** sets schedule and retention for protected items associated with a vault. Policy JSON shapes differ between Recovery Services (classic VM policy) and Backup vault (Data Protection policy); declare the type the exercise names. **Backup** creates recovery points; **restore** materializes data from a recovery point to an original or alternate location. Those operations are portal/CLI (and optional `[LAB]`) in this unit—Bicep still owns vaults and policies.

Backup **reports and alerts** surface job success/failure and health. Recovery Services overview: monitoring gives "a transparent view of your Azure Backup and Azure Site Recovery jobs, get notification of an undesirable event with alerts, monitor metrics and health, and track your historical data with reports." Source: <https://learn.microsoft.com/azure/backup/backup-azure-recovery-services-vault-overview>. Read them in the portal or CLI; do not invent job output.

### Cost: protected instances are monthly

Azure Backup bills a **protected instance** fee plus backup storage. Pricing FAQ: "Protected instances: This is the primary billing unit for Azure Backup. Customers pay for the number of instances that are protected with the Azure backup service" And: "An instance is protected once you configure a backup policy for the computer, server, or database, and create a backup copy of the data." Source: <https://azure.microsoft.com/pricing/details/backup/>. Tables on that page price **"Azure Backup price per month"** / **"Protected instance price per month"** — not per hour. Same FAQ on mid-month start: "No, usage is prorated based on the number of days in a month that an instance has been protected."

**Cost (SPEC 10.7 East US):** Retail API listed a single **Azure VM Protected Instance** meter at **$10.00/month**; LRS backup storage **$0.0224/GB-month**. SPEC 10.7: instance fee is a monthly meter, not hourly; a short lab that enables backup can still incur the month's instance charge. Est. lab: **up to ~$10 in the month you protect a VM**, plus cents of LRS for a small disk. Always `lab-down` and follow purge warnings. Cite also [Backup pricing](https://azure.microsoft.com/pricing/details/backup/).

### Soft delete and vault deletion

Soft delete is on by default for Recovery Services vaults. FAQ: "No, it's a built-in feature and enabled by default for all the Recovery Services vaults." Retention after delete: "No, it's fixed to 14 days of additional retention after the delete operation." Default soft-delete storage: "No, this 14-day additional retention comes free of cost as a part of soft-delete functionality." Source: <https://learn.microsoft.com/azure/backup/soft-delete-azure-backup-faq>. "The Recovery Services vault can't be deleted if there are backup items in soft-deleted state in the vault." Same FAQ.

Delete-vault Learn page lists blockers including soft-deleted items and the portal/CLI purge path (disable soft delete, undelete, delete again) before the vault resource itself can go. Source: <https://learn.microsoft.com/azure/backup/backup-azure-delete-vault>. **Deleting a vault or items does not stop billing the moment you click delete** if soft-deleted data or leftover protection remains—follow `lab-down` purge warnings (SPEC 10.7). Soft-delete's default 14-day window is Learn's fixed security retention, not a policy value you invent in exercises.

### Azure Site Recovery

"Azure Site Recovery (ASR) provides infrastructure resiliency for your business-critical workloads by providing continuous replication, failover, and recovery capabilities." "Site Recovery replicates workloads running on physical and virtual machines (VMs) from a primary site to a secondary location. When an outage occurs at your primary site, you fail over to a secondary location, and access apps from there." Source: <https://learn.microsoft.com/azure/site-recovery/site-recovery-overview>. Azure-to-Azure is the course scenario: replicate a VM to a paired region, optional test failover, then tear replication down.

**Cost (SPEC 10.7):** ASR instance **$25.00/month** after the **first 31 days free** per protected instance. Pricing page: "Azure Site Recovery is billed based on number of instances protected. Every instance that is protected with Azure Site Recovery is free for the first 31 days, as noted below." FAQ on that page: "Yes, even though Azure Site Recovery is free during the first 31 days of a protected instance, you might incur charges for Azure Storage, storage transactions, and data transfer. A recovered virtual machine might also incur Azure compute charges." Source: <https://azure.microsoft.com/pricing/details/site-recovery/>. Leaving replication past day 31 adds **$25/month** per VM; failover creates target compute you must delete. Default path: `[EXPLAIN]` plus a Microsoft Learn sandbox; live ASR is opt-in same-day `[LAB]` with `up.bicep` / `lab-up` / `lab-down`.

## Worked example: Soft-deleted item still blocks the vault

You protect a small lab VM to `lagb-rsv-monkdemo`, finish the restore drill, stop backup with delete data, then immediately try `lab-down` to remove the vault. Delete fails while the item sits in soft delete.

Learn soft-delete FAQ: vault cannot be deleted with soft-deleted items present; items permanently clear after 14 days unless you disable soft delete, undelete, and delete again to purge. SPEC 10.7: soft-delete blocks vault deletion until undelete and purge; default 14-day soft-delete storage is not billed, but longer retention is. Protected-instance fees are a monthly meter, not hourly—enabling protection, even briefly, can still incur the month's instance charge (SPEC 10.7).

**The plausible wrong reading.** You might expect "delete vault" to be as final as deleting a resource group of VMs, and that a two-hour lab cannot produce a monthly line item. Soft-deleted backup data keeps the vault alive; the protected-instance meter is monthly, not hourly.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| Recovery Services vault vs Backup vault | RSV: VMs and classic workloads (+ ASR config). Backup vault: newer Data Protection workloads (Blob, PostgreSQL, and peers). |
| Backup vs Site Recovery | Backup stores recovery points for restore. ASR continuously replicates for failover to another region. |
| Protected instance fee vs storage | Instance fee is monthly per protected item. Storage is per GB-month of backup data. |
| Soft delete vs policy retention | Soft delete is a post-delete safety window (default 14 days, Learn). Policy retention is how long recovery points live while protected. |
| ASR free days vs free lab | First 31 days waive the ASR **instance** fee only; storage, egress, and failover compute still bill. |
| Test failover vs production failover | Test failover validates without breaking replication; production failover changes where the workload runs. |

## Official docs

These are reference, not the reading. The lesson is the reading; the links are where you go to confirm or go deeper.

- [Recovery Services vault overview](https://learn.microsoft.com/azure/backup/backup-azure-recovery-services-vault-overview)
- [Backup vault overview](https://learn.microsoft.com/azure/backup/backup-vault-overview)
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

1. No. The fee is a monthly meter, not hourly; a short lab can still incur the month's instance charge (SPEC 10.7; Backup pricing tables are per month).
2. No. Soft-delete FAQ: the vault can't be deleted while soft-deleted items remain.
3. No. Site Recovery pricing FAQ: storage, transactions, data transfer, and recovered VM compute can still bill during the free instance window.
4. Backup vault. Learn Backup vault overview lists Azure Blob among newer workloads.
5. $25.00 per protected instance per month (SPEC 10.7; Site Recovery pricing).

</details>

## Takeaways

- Declare the vault kind the workload requires; RSV and Backup vault are not interchangeable.
- Protected-instance fees are a monthly meter, not hourly, so a short backup lab can still incur the month's instance charge.
- Soft delete keeps deleted backup data for a fixed Learn window and blocks vault deletion until purged—`lab-down` warnings are mandatory.
- ASR instance fee is free 31 days, then $25/month; storage, egress, and failover compute bill inside the free window too.
- Default ASR path is explain/sandbox; live replication is same-day opt-in only—never leave protection or replication overnight.

## Exercises

Fixed exercise slugs from Jack (will not change). Starters are not on `main` yet.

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
