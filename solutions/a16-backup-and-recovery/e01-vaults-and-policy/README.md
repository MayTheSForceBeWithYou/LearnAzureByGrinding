# a16-e01-vaults-and-policy `[WRITE]` (S)

## Goal

Declare both vault kinds and a Standard VM backup policy in Bicep: a Recovery Services vault `rsv-a16e01-*`, a Backup vault (Data Protection vault) `dpv-a16e01-*`, and policy `pol-a16e01-*`.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- One `Microsoft.RecoveryServices/vaults` whose name starts with `rsv-a16e01-`. SKU `RS0` with `tier: 'Standard'` (ARM: name is RS0, tier is standard). Source: <https://learn.microsoft.com/azure/templates/microsoft.recoveryservices/vaults> (`sku.name`: "Name of SKU is RS0 (Recovery Services 0th version) and the tier is standard tier"). Storage redundancy is **not** the SKU; set it on `backupstorageconfig` if you add that child. Overview: <https://learn.microsoft.com/azure/backup/backup-azure-recovery-services-vault-overview>.
- One `Microsoft.DataProtection/backupVaults` whose name starts with `dpv-a16e01-`. `identity.type: 'SystemAssigned'`. `properties.storageSettings`: `datastoreType: 'VaultStore'`, `type: 'LocallyRedundant'`. Backup vaults hold newer workloads (Blob, PostgreSQL, disks, and so on), not IaaS VM backup. Source: <https://learn.microsoft.com/azure/backup/backup-vault-overview>.
- One `Microsoft.RecoveryServices/vaults/backupPolicies` whose name starts with `pol-a16e01-`, parented to the Recovery Services vault. `backupManagementType: 'AzureIaasVM'`. `policyType: 'V1'` (Standard). Daily `SimpleSchedulePolicy`. `scheduleRunTimes` **and** `retentionTimes` both `2025-01-01T02:00:00Z` (the date is a schedule clock, not a one-off run). Daily retention **30** days. Instant restore snapshots **2** days (Standard V1 range is 1–5, default 2). Source: <https://learn.microsoft.com/azure/backup/backup-azure-vms-automation> (Configuring Instant restore snapshot retention: "The default value will be 2. You can set the value with a minimum of 1 and maximum of 5.").
- Location from `location`. `tags: tags`. API `2024-04-01` compiles on the course Bicep pin. No PSRule suppression.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

`Microsoft.RecoveryServices/vaults@2024-04-01` named `rsv-a16e01-…`, `sku: { name: 'RS0', tier: 'Standard' }`. `Microsoft.DataProtection/backupVaults@2024-04-01` named `dpv-a16e01-…`, SystemAssigned identity, VaultStore LocallyRedundant. Child `backupPolicies` named `pol-a16e01-…` with AzureIaasVM V1 Daily `2025-01-01T02:00:00Z`, retention 30, instant 2.

</details>
