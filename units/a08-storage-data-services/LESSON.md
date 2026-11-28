# A08: Azure Files and Blob Storage

## Advance organizer

You have created storage accounts with IP firewall rules, managed access keys, and understood SAS tokens. This unit teaches Azure Files and Blob Storage data services: creating file shares and blob containers, configuring access tiers and quotas, enabling soft delete and snapshots for file shares, managing blob lifecycle rules and versioning, configuring identity-based access for Azure Files, and using AzCopy and Storage Explorer. After this unit you can declare shares and containers in Bicep with the correct tier and retention settings, explain when lifecycle rules tier or delete blobs, describe what identity-based Files authentication requires to mount a share, and use AzCopy and Storage Explorer to copy and verify storage data.

You must already know: **A00** (Bicep language), **A01** (deployments and ARM), **A03** (resource organization), **A04** (Policy and RBAC), **A06** (storage accounts), and **A07** (storage access).

After this unit you can:
- Declare Azure file shares and blob containers in Bicep with specified quotas, access tiers, and soft-delete retention
- Configure blob lifecycle management rules to tier blobs to Cool or Archive, or delete blobs and previous versions
- Enable blob versioning and understand how lifecycle rules apply to current and previous versions
- Explain what identity-based authentication for Azure Files requires (hybrid identities, Microsoft Entra Kerberos, AADDS, or on-prem AD DS)
- Describe file share snapshots (point-in-time, read-only, incremental) and their relationship to soft delete
- Use AzCopy to copy data recursively with Entra authentication and inspect storage accounts in Azure Storage Explorer

## Foundations

### Azure file shares

An **Azure file share** is a fully managed SMB or NFS share in the cloud. You mount it from Windows, Linux, or macOS the same way you mount a traditional file server share. File shares support standard file operations (create, read, write, delete, rename, list), file locks, and directory structure. See <https://learn.microsoft.com/azure/storage/files/storage-files-introduction>.

You declare a file share in Bicep as `Microsoft.Storage/storageAccounts/fileServices/shares`:

```bicep
param storageAccountName string

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: storageAccountName
}

resource fileService 'Microsoft.Storage/storageAccounts/fileServices@2023-05-01' = {
  parent: storage
  name: 'default'
}

resource share 'Microsoft.Storage/storageAccounts/fileServices/shares@2023-05-01' = {
  parent: fileService
  name: 'myshare'
  properties: {
    shareQuota: 100
    accessTier: 'TransactionOptimized'
  }
}
```

**shareQuota** is the maximum size of the share in GiB (1–102400 for standard storage accounts, 100–102400 for premium). You pay for the provisioned size in premium accounts and for the used size in standard accounts. **accessTier** determines the pricing tier for standard file shares: `TransactionOptimized` (optimized for high transaction workloads, lowest per-transaction cost), `Hot` (optimized for general-purpose file sharing), or `Cool` (cost-optimized for archival storage, lowest per-GiB storage cost but higher per-transaction cost). Premium file shares do not have an access tier property; they are always provisioned performance. See <https://learn.microsoft.com/azure/storage/files/storage-files-planning#storage-tiers>.

### File share soft delete and snapshots

**File share soft delete** protects file shares from accidental deletion. When you delete a share with soft delete enabled, it is retained for a specified number of days (1–365). During the retention period, you can undelete the share and restore all its files. After the retention period expires, Azure permanently deletes the share. You enable soft delete via the `fileServices/default` resource under the storage account:

```bicep
resource fileService 'Microsoft.Storage/storageAccounts/fileServices@2023-05-01' = {
  parent: storage
  name: 'default'
  properties: {
    shareDeleteRetentionPolicy: {
      enabled: true
      days: 7
    }
  }
}
```

Soft-deleted shares continue to accrue storage charges during the retention period. See <https://learn.microsoft.com/azure/storage/files/storage-files-enable-soft-delete>.

**File share snapshots** are point-in-time, read-only copies of a share. Snapshots are incremental: only the blocks that changed since the last snapshot are stored, so the first snapshot is a full copy and subsequent snapshots store deltas. You create a snapshot with `az storage share-rm snapshot --storage-account <account> --name <share>`. Snapshots are useful for backup, versioning, and recovery. If you accidentally delete or corrupt a file, you can restore it from a snapshot. See <https://learn.microsoft.com/azure/storage/files/storage-snapshots-files>.

Snapshots and soft delete are independent features. Soft delete protects the share from deletion. Snapshots protect individual files from corruption or accidental changes. When you delete a share that has snapshots, the share is soft-deleted along with its snapshots. If you undelete the share, the snapshots are restored. If you do not undelete the share before the retention period expires, both the share and its snapshots are permanently deleted.

### Blob containers

A **blob container** is a logical grouping of blobs. Every blob in Azure Storage lives in a container. Containers do not support nested containers; they are a flat namespace. You declare a blob container in Bicep as `Microsoft.Storage/storageAccounts/blobServices/containers`:

```bicep
param storageAccountName string

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: storageAccountName
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storage
  name: 'default'
}

resource container 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: blobService
  name: 'mycontainer'
  properties: {
    publicAccess: 'None'
  }
}
```

**publicAccess** determines anonymous read access: `None` (no anonymous access, the default and recommended setting), `Blob` (anonymous read access for blobs only), or `Container` (anonymous read access for blobs and container metadata and blob list). The storage account's `allowBlobPublicAccess` property must be `true` for `publicAccess: 'Blob'` or `'Container'` to work. This course sets `allowBlobPublicAccess: false` by default. See <https://learn.microsoft.com/azure/storage/blobs/anonymous-read-access-configure>.

### Blob access tiers

Azure Blob Storage supports three access tiers for block blobs: **Hot**, **Cool**, and **Archive**. The tier determines the storage cost and data-access cost:

- **Hot**: optimized for data that is accessed frequently. Highest storage cost per GiB, lowest data-access cost. This is the default tier for new blobs.
- **Cool**: optimized for data that is infrequently accessed and stored for at least 30 days. Lower storage cost per GiB than Hot, higher data-access cost. A blob in the Cool tier has a minimum storage duration of 30 days; if you delete or tier-up a Cool blob before 30 days, you pay an early deletion charge.
- **Archive**: optimized for data that is rarely accessed and stored for at least 180 days. Lowest storage cost per GiB, highest data-access cost and latency. Archive blobs are offline; you must rehydrate (tier up to Hot or Cool) before reading. Early deletion charge applies if you delete or tier-up an Archive blob before 180 days.

You set the default access tier at the storage account level (Hot or Cool, not Archive). Individual blobs can override the account default by setting their own tier. The Archive tier is blob-level only. See <https://learn.microsoft.com/azure/storage/blobs/access-tiers-overview>.

### Blob lifecycle management

**Blob lifecycle management** automatically tiers or deletes blobs based on rules you define. A lifecycle policy contains one or more rules, each with a filter (prefix, blob types, blob index tags) and actions. Actions include:

- **tierToCool**: move the blob to the Cool tier after a specified number of days since last modification or creation.
- **tierToArchive**: move the blob to the Archive tier.
- **delete**: delete the blob.
- **tier/delete actions for previous versions** (when blob versioning is enabled): move or delete previous versions of a blob after a specified number of days since the version was created.

You declare a lifecycle policy in Bicep as `Microsoft.Storage/storageAccounts/managementPolicies`:

```bicep
resource lifecyclePolicy 'Microsoft.Storage/storageAccounts/managementPolicies@2023-05-01' = {
  parent: storage
  name: 'default'
  properties: {
    policy: {
      rules: [
        {
          name: 'tier-to-cool'
          enabled: true
          type: 'Lifecycle'
          definition: {
            filters: {
              blobTypes: ['blockBlob']
              prefixMatch: ['archive/']
            }
            actions: {
              baseBlob: {
                tierToCool: {
                  daysAfterModificationGreaterThan: 30
                }
              }
            }
          }
        }
      ]
    }
  }
}
```

This rule moves block blobs in the `archive/` prefix to the Cool tier 30 days after last modification. Lifecycle rules are evaluated once per day (or longer; the exact schedule is not documented). A blob is acted on at most once per evaluation run. See <https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-overview> and <https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-policy-configure>.

Lifecycle rules can include actions for previous versions when blob versioning is enabled. For example, `definition.actions.version.delete` with `daysAfterCreationGreaterThan` deletes previous versions after a specified number of days. The rule applies only to previous versions, not the current version. See <https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-overview#move-data-based-on-last-accessed-time>.

### Blob versioning

**Blob versioning** automatically maintains previous versions of a blob. When you overwrite or delete a blob, Azure Storage saves the current version as a previous version and creates a new current version. Each version has a unique version ID. You enable blob versioning via the `blobServices/default` resource:

```bicep
resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storage
  name: 'default'
  properties: {
    isVersioningEnabled: true
  }
}
```

Blob versioning protects against accidental overwrites and deletes. You can restore a previous version by promoting it to the current version. Versioning is a prerequisite for object replication (taught in A06). See <https://learn.microsoft.com/azure/storage/blobs/versioning-overview>.

Blob versioning incurs storage costs for every version. Use lifecycle management rules to delete old previous versions after a retention period (for example, `definition.actions.version.delete` with `daysAfterCreationGreaterThan: 90`).

### Identity-based access for Azure Files

**Identity-based access** for Azure Files allows you to mount a file share using Microsoft Entra credentials instead of the storage account key. You configure identity-based authentication at the storage account level by setting `azureFilesIdentityBasedAuthentication` in the account properties. This property specifies the directory service type: `AADDS` (Microsoft Entra Domain Services), `AD` (on-premises Active Directory Domain Services integrated with Entra via Microsoft Entra Connect), or `AADKERB` (Microsoft Entra Kerberos). See <https://learn.microsoft.com/azure/storage/files/storage-files-identity-auth-active-directory-enable>.

Deploying the `azureFilesIdentityBasedAuthentication` property in Bicep enables the feature at the account level. However, **mounting the file share with Entra identities requires hybrid identities**: the user or VM must be domain-joined or have a Kerberos ticket issued by Microsoft Entra Kerberos (AADKERB), Microsoft Entra Domain Services (AADDS), or on-premises AD DS. Cloud-only Entra users (users who exist only in Entra ID and are not synced from on-prem AD) cannot mount a file share with Entra authentication unless you use Microsoft Entra Kerberos. This course does not build Microsoft Entra Kerberos, AADDS, or on-prem AD DS integration, so identity-based Files access is taught as a Bicep declaration and an explanation of the mounting requirements, not a hands-on lab. See <https://learn.microsoft.com/azure/storage/files/storage-files-identity-auth-hybrid-identities-enable>.

After enabling identity-based authentication, you assign RBAC roles at the share level to grant permissions. Common roles include **Storage File Data SMB Share Contributor** (read, write, delete), **Storage File Data SMB Share Elevated Contributor** (read, write, delete, modify NTFS ACLs), and **Storage File Data SMB Share Reader** (read-only). The role assignment is a standard `Microsoft.Authorization/roleAssignments` resource (taught in A04). See <https://learn.microsoft.com/azure/storage/files/storage-files-identity-assign-permissions>.

### AzCopy

**AzCopy** is a command-line utility for copying data to and from Azure Storage. It supports blobs, files, and tables. AzCopy can authenticate with Entra credentials (`azcopy login`), a SAS token, or a storage account key. When you authenticate with Entra, you must have the appropriate RBAC role (such as Storage Blob Data Contributor) to read or write data. See <https://learn.microsoft.com/azure/storage/common/storage-use-azcopy-v10>.

Common AzCopy commands:

- **azcopy login**: authenticate with Entra credentials. Opens a browser for OAuth sign-in.
- **azcopy list**: list blobs in a container or files in a share.
- **azcopy copy**: copy data between local and remote, or between two remote locations. Use `--recursive` to copy directories.
- **azcopy sync**: synchronize a source and destination (one-way sync, like rsync).

AzCopy is optimized for large data transfers. It automatically splits files into blocks, uploads in parallel, and retries on transient errors.

### Azure Storage Explorer

**Azure Storage Explorer** is a desktop application (Windows, macOS, Linux) for browsing and managing Azure Storage accounts. It provides a graphical interface for uploading, downloading, copying, and deleting blobs and files, managing containers and shares, viewing properties and metadata, and generating SAS tokens. Storage Explorer authenticates with Entra credentials, a storage account key, a SAS token, or an Entra account with RBAC permissions. See <https://learn.microsoft.com/azure/vs-azure-tools-storage-manage-with-storage-explorer>.

Storage Explorer is useful for exploring storage accounts, verifying deployments, and troubleshooting access issues. It is not a replacement for AzCopy or the CLI for scripted or bulk operations, but it is faster than the portal for ad-hoc browsing.

## Worked example: A lifecycle rule that never runs

You create a lifecycle management policy with a rule that moves blobs to the Cool tier 30 days after creation (`daysAfterCreationGreaterThan: 30`). You upload a blob on November 1. On December 2 (31 days later), the blob is still in the Hot tier. The rule has not run.

This happens because lifecycle rules are evaluated **once per day or longer**. The official lifecycle management overview states: "Lifecycle management policies run once per day. Policy changes can take up to 24 hours to go into effect. Once the policy is in effect, it could take up to 24 hours for some actions to run for the first time." See <https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-overview#lifecycle-management-policy-definition>. The evaluation schedule is not guaranteed; Azure may take longer than 24 hours to evaluate the policy, especially for large storage accounts.

After the policy runs, the blob is tiered to Cool. Lifecycle rules do not tier or delete blobs immediately upon crossing the day threshold. The blob remains in the Hot tier until the next policy evaluation. If your workload requires immediate tiering, you must tier the blob manually with the CLI (`az storage blob set-tier`) or the portal.

**The plausible wrong reading.** You might expect that lifecycle rules are evaluated continuously or hourly, and that a blob is tiered or deleted as soon as it crosses the day threshold. That is not true. Lifecycle management is a background job that runs at most once per day, and Azure makes no guarantees about the exact run time. For time-sensitive tiering, use manual tiering or a scheduled job.

## Worked example: Soft delete protects the share, snapshots protect the files

You have a file share with soft delete enabled (7-day retention) and a snapshot taken yesterday. Today, a user accidentally deletes the share. The share is soft-deleted and retained for 7 days. During those 7 days, you can undelete the share in the portal or CLI, and all files and snapshots are restored.

If you do not undelete the share within 7 days, Azure permanently deletes it, along with all snapshots. The snapshots do not remain after the share is purged.

Now consider a different scenario: the share exists, but a user accidentally deletes a file (not the whole share). The share has a snapshot taken before the file was deleted. You can restore the file by copying it from the snapshot. Soft delete does not help here because the share was not deleted; only a file in the share was deleted. Snapshots protect individual files; soft delete protects the share itself.

**The plausible wrong reading.** You might expect that soft delete retains individual files after they are deleted. That is not true. Soft delete is a share-level feature; it retains the entire share after deletion. File-level protection is provided by snapshots. If you delete a file and want to restore it, you need a snapshot taken before the deletion. If you delete the entire share and want to restore it, you need soft delete enabled, or you need to undelete the share before the retention period expires. See <https://learn.microsoft.com/azure/storage/files/storage-files-enable-soft-delete> and <https://learn.microsoft.com/azure/storage/files/storage-snapshots-files>.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| File share vs blob container | A file share is an SMB or NFS share with directory structure, file locks, and standard file operations. A blob container is a flat namespace for blobs (no directory structure, though blob names can contain slashes to simulate folders). File shares support mounting from Windows/Linux/macOS; blob containers are accessed via REST API, SDKs, or tools like AzCopy. |
| File share access tier vs blob access tier | File shares (standard) have three tiers: TransactionOptimized, Hot, Cool. Blob access tiers are Hot, Cool, Archive. File share tiers optimize for transaction cost or storage cost; blob tiers optimize for storage cost and data-access latency. Archive is blob-only and requires rehydration before reading. |
| File share soft delete vs blob soft delete | File share soft delete retains the entire share for a retention period after deletion. Blob soft delete retains individual blobs (or blob versions/snapshots) after deletion. Both are independent retention settings configured via the `fileServices/default` or `blobServices/default` child resource. |
| File share snapshots vs blob versioning | File share snapshots are point-in-time, read-only copies of a share. Blob versioning automatically maintains previous versions of a blob when you overwrite or delete it. Snapshots are incremental (only changed blocks are stored); versioning stores every version. Snapshots are user-initiated; versioning is automatic. |
| Lifecycle rule evaluation | Lifecycle rules are evaluated once per day or longer. Policy changes take up to 24 hours to go into effect, and actions may take up to 24 hours to run for the first time. Azure makes no guarantees about the exact schedule. Blobs are not tiered or deleted immediately upon crossing the day threshold. |
| tierToCool vs tierToArchive | tierToCool moves a blob to the Cool tier (online, readable, minimum 30-day storage duration). tierToArchive moves a blob to the Archive tier (offline, must rehydrate before reading, minimum 180-day storage duration). Early deletion charges apply if you delete or tier up before the minimum duration. |
| Blob lifecycle actions: baseBlob vs version | `definition.actions.baseBlob` applies to the current version of a blob. `definition.actions.version` applies only to previous versions (requires blob versioning). A single rule can have both. For example, tier the current version to Cool after 30 days and delete previous versions after 90 days. |
| Identity-based Files access: deployment vs mounting | Deploying `azureFilesIdentityBasedAuthentication` enables the feature at the storage account level. Mounting the share with Entra credentials requires hybrid identities (domain-joined VMs or users, Microsoft Entra Kerberos, AADDS, or on-prem AD DS). Cloud-only Entra users cannot mount a file share with Entra authentication without Microsoft Entra Kerberos. |
| AzCopy vs Storage Explorer | AzCopy is a command-line tool optimized for large data transfers and scripted operations. Storage Explorer is a desktop GUI for browsing, uploading, downloading, and managing storage accounts. Use AzCopy for bulk transfers or automation; use Storage Explorer for ad-hoc browsing and troubleshooting. |

## Official docs

These are reference, not the reading. The lesson is the reading; the links are where you go to confirm or go deeper.

- [Azure Files overview](https://learn.microsoft.com/azure/storage/files/storage-files-introduction)
- [Azure Files planning guide (storage tiers)](https://learn.microsoft.com/azure/storage/files/storage-files-planning#storage-tiers)
- [Enable soft delete for file shares](https://learn.microsoft.com/azure/storage/files/storage-files-enable-soft-delete)
- [File share snapshots overview](https://learn.microsoft.com/azure/storage/files/storage-snapshots-files)
- [Configure anonymous read access for containers and blobs](https://learn.microsoft.com/azure/storage/blobs/anonymous-read-access-configure)
- [Hot, Cool, and Archive access tiers](https://learn.microsoft.com/azure/storage/blobs/access-tiers-overview)
- [Lifecycle management overview](https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-overview)
- [Configure a lifecycle management policy](https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-policy-configure)
- [Blob versioning overview](https://learn.microsoft.com/azure/storage/blobs/versioning-overview)
- [Enable identity-based authentication for Azure Files](https://learn.microsoft.com/azure/storage/files/storage-files-identity-auth-active-directory-enable)
- [Enable hybrid identities for Azure Files](https://learn.microsoft.com/azure/storage/files/storage-files-identity-auth-hybrid-identities-enable)
- [Assign share-level permissions](https://learn.microsoft.com/azure/storage/files/storage-files-identity-assign-permissions)
- [Get started with AzCopy](https://learn.microsoft.com/azure/storage/common/storage-use-azcopy-v10)
- [Get started with Storage Explorer](https://learn.microsoft.com/azure/vs-azure-tools-storage-manage-with-storage-explorer)
- [az storage share-rm](https://learn.microsoft.com/cli/azure/storage/share-rm)
- [Microsoft.Storage/storageAccounts/fileServices/shares](https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/fileservices/shares)
- [Microsoft.Storage/storageAccounts/blobServices/containers](https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/blobservices/containers)

## Check yourself

1. **A file share has soft delete enabled (7-day retention) and a snapshot taken yesterday. A user accidentally deletes a file (not the whole share). Can you restore the file from soft delete?**
2. **A lifecycle rule tiers blobs to Cool after 30 days. You upload a blob on November 1. On December 2 (31 days later), is the blob guaranteed to be in the Cool tier?**
3. **You enable identity-based authentication for a file share with `azureFilesIdentityBasedAuthentication.directoryServiceOptions: 'AADDS'`. Can a cloud-only Entra user (not synced from on-prem AD) mount the share with Entra credentials if Microsoft Entra Domain Services is not deployed?**
4. **A blob is in the Archive tier. A user tries to read it. What happens?**
5. **You have blob versioning enabled. A lifecycle rule has `definition.actions.version.delete` with `daysAfterCreationGreaterThan: 90`. Does this rule delete the current version of the blob or previous versions?**

<details>
<summary>Answers</summary>

1. No. Soft delete protects the share from deletion, not individual files. To restore a file, you must copy it from a snapshot taken before the file was deleted. Snapshots are point-in-time, read-only copies of the share; they protect individual files. See <https://learn.microsoft.com/azure/storage/files/storage-files-enable-soft-delete> and <https://learn.microsoft.com/azure/storage/files/storage-snapshots-files>.
2. No. Lifecycle rules are evaluated once per day or longer, and policy changes take up to 24 hours to go into effect. After the policy runs, the blob is tiered to Cool, but Azure makes no guarantees about the exact run time. The blob may still be in the Hot tier on December 2. See <https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-overview#lifecycle-management-policy-definition>.
3. No. Mounting a file share with Entra credentials requires hybrid identities: the user or VM must be domain-joined or have a Kerberos ticket issued by Microsoft Entra Kerberos (AADKERB), Microsoft Entra Domain Services (AADDS), or on-prem AD DS. If AADDS is not deployed and the user is cloud-only, the mount will fail. Deploying `azureFilesIdentityBasedAuthentication` enables the feature at the account level but does not create the required directory service. See <https://learn.microsoft.com/azure/storage/files/storage-files-identity-auth-hybrid-identities-enable>.
4. The request fails. Archive blobs are offline. You must rehydrate (tier up to Hot or Cool) before reading. Rehydration can take up to 15 hours for standard priority, or less than 1 hour for high priority. See <https://learn.microsoft.com/azure/storage/blobs/access-tiers-overview>.
5. Previous versions only. The `definition.actions.version` section applies to previous versions of a blob (requires blob versioning). To delete the current version, use `definition.actions.baseBlob.delete`. A single rule can have both actions. See <https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-overview>.

</details>

## Takeaways

- File shares have a quota (1–102400 GiB) and an access tier (TransactionOptimized, Hot, Cool for standard accounts). Premium file shares do not have an access tier. Soft delete protects the share from deletion (retention period 1–365 days). Snapshots are point-in-time, read-only, incremental copies that protect individual files.
- Blob containers hold blobs in a flat namespace. Blob access tiers (Hot, Cool, Archive) optimize storage cost and data-access latency. Cool has a 30-day minimum storage duration; Archive has a 180-day minimum. Early deletion charges apply if you delete or tier up before the minimum.
- Lifecycle management rules tier or delete blobs based on filters (prefix, blob types, blob index tags) and actions (tierToCool, tierToArchive, delete). Rules are evaluated once per day or longer. Policy changes take up to 24 hours to go into effect. `definition.actions.baseBlob` applies to the current version; `definition.actions.version` applies to previous versions (requires blob versioning).
- Blob versioning automatically maintains previous versions of a blob when you overwrite or delete it. Each version has a unique version ID. Use lifecycle rules to delete old previous versions after a retention period.
- Identity-based access for Azure Files: deploying `azureFilesIdentityBasedAuthentication` enables the feature at the storage account level. Mounting the share with Entra credentials requires hybrid identities (Microsoft Entra Kerberos, AADDS, or on-prem AD DS). Cloud-only Entra users cannot mount without Microsoft Entra Kerberos. After enabling, assign RBAC roles (Storage File Data SMB Share Contributor, Reader, or Elevated Contributor) at the share level.
- AzCopy is a command-line tool for copying data to and from Azure Storage. Authenticate with Entra (`azcopy login`), a SAS token, or a key. Use `--recursive` to copy directories. Storage Explorer is a desktop GUI for browsing and managing storage accounts. Use AzCopy for bulk transfers; use Storage Explorer for ad-hoc browsing.

## Exercises

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-file-share-soft-delete | WRITE | S | A file share you can undelete: `shareDeleteRetentionPolicy` + share with quota and tier |
| 2 | e02-blob-lifecycle-rule | WRITE | M | Tier and expire old blobs: prefix filter, Cool 30 / Archive 90 / delete 365, plus versioning and previous-version delete |
| 3 | e03-identity-based-files-access | WRITE | S | Entra access to a file share: `azureFilesIdentityBasedAuthentication` + explain mounting requirements (no live mount; hybrid identities needed) |
| 4 | e04-lifecycle-outcome | PREDICT | S | Where is this blob in 100 days? Given a lifecycle rule, predict tier and existence |
| 5 | e05-soft-delete-disabled | BUG | S | Undelete that doesn't work: soft delete declared but `enabled: false` |
| 6 | e06-azcopy-and-storage-explorer | CLI, PORTAL | M | Copy blobs with `azcopy copy --recursive --auth-mode login`; browse with Storage Explorer |

## Drills

| # | Folder | Skill |
|---|--------|-------|
| 1 | r01-file-share-snapshot | Create a file share snapshot with `az storage share-rm snapshot` (concept: point-in-time, read-only, incremental) |
| 2 | r02-lifecycle-delete-rule | Declare a lifecycle management rule that deletes blobs after 365 days (using `definition.actions.baseBlob.delete`) |
