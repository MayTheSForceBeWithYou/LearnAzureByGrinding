# A08: Azure Files and Blob Storage

## Advance organizer

You have created storage accounts with IP firewall rules, managed access keys, and understood SAS tokens. This unit teaches Azure Files and Blob Storage data services: creating file shares and blob containers, configuring access tiers and quotas, enabling soft delete and snapshots for file shares, managing blob lifecycle rules and versioning, configuring identity-based access for Azure Files, and using AzCopy and Storage Explorer.

You must already know: **A00** (Bicep language), **A01** (deployments and ARM), **A03** (resource organization), **A04** (Policy and RBAC), **A06** (storage accounts), and **A07** (storage access).

After this unit you can:
- Declare file shares and blob containers in Bicep with quotas, access tiers, and soft-delete retention
- Configure blob lifecycle rules to tier blobs to Cool or Archive, or delete blobs and previous versions
- Enable blob versioning and understand how lifecycle rules apply to current and previous versions
- Explain what identity-based Files authentication requires (hybrid identities, Entra Kerberos, AADDS, or AD DS)
- Describe file share snapshots (point-in-time, read-only, incremental) and their relationship to soft delete
- Use AzCopy to copy data with Entra authentication and inspect storage accounts in Storage Explorer

## Foundations

### Azure file shares

An **Azure file share** is a fully managed SMB or NFS share in the cloud. You mount it from Windows, Linux, or macOS the same way you mount a traditional file server share. File shares support standard file operations, file locks, and directory structure. See <https://learn.microsoft.com/azure/storage/files/storage-files-introduction>. You declare a file share in Bicep as `Microsoft.Storage/storageAccounts/fileServices/shares`:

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

**shareQuota** is the maximum size in GiB (1–102400 for standard, 100–102400 for premium). You pay for provisioned size in premium accounts and used size in standard accounts. **accessTier** determines the pricing tier for standard shares: `TransactionOptimized` (lowest per-transaction cost), `Hot` (general-purpose), or `Cool` (lowest storage cost, higher transaction cost). Premium shares have no access tier. See <https://learn.microsoft.com/azure/storage/files/storage-files-planning#storage-tiers>.

### File share soft delete and snapshots

**File share soft delete** protects file shares from accidental deletion. When you delete a share with soft delete enabled, it is retained for a specified number of days (1–365). During the retention period, you can undelete the share and restore all its files. You enable soft delete via the `fileServices/default` resource:

```bicep
param storageAccountName string

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: storageAccountName
}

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

**File share snapshots** are point-in-time, read-only copies of a share. Snapshots are incremental: only changed blocks are stored. Snapshots protect individual files from corruption or accidental changes. See <https://learn.microsoft.com/azure/storage/files/storage-snapshots-files>.

Snapshots and soft delete are independent. Soft delete protects the share from deletion. Snapshots protect individual files. When you delete a share with snapshots, both are soft-deleted. If you undelete the share, snapshots are restored. If not, both are permanently deleted after the retention period.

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

**publicAccess** determines anonymous read access: `None` (default, recommended), `Blob` (anonymous read for blobs), or `Container` (anonymous read for blobs and metadata). The account's `allowBlobPublicAccess` must be `true` for `Blob` or `Container` to work. This course sets `allowBlobPublicAccess: false` by default. See <https://learn.microsoft.com/azure/storage/blobs/anonymous-read-access-configure>.

### Blob access tiers

Azure Blob Storage supports three tiers: **Hot** (frequent access, highest storage cost, lowest access cost), **Cool** (infrequent access, 30-day minimum, early deletion charge before 30 days), and **Archive** (rare access, 180-day minimum, offline, must rehydrate before reading). You set the default tier at account level (Hot or Cool, not Archive). Individual blobs can override the default. See <https://learn.microsoft.com/azure/storage/blobs/access-tiers-overview>.

### Blob lifecycle management

**Blob lifecycle management** automatically tiers or deletes blobs based on rules you define. A lifecycle policy contains rules with filters (prefix, blob types, blob index tags) and actions (tierToCool, tierToArchive, delete). When versioning is enabled, rules can also act on previous versions. You declare a lifecycle policy in Bicep as `Microsoft.Storage/storageAccounts/managementPolicies`:

```bicep
param storageAccountName string

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: storageAccountName
}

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

This rule moves block blobs in the `archive/` prefix to the Cool tier 30 days after last modification. The lifecycle management overview states: "When you add or edit the rules of a lifecycle policy, it can take up to 24 hours for changes to go into effect and for the first execution to start." and "An active policy processes objects periodically, and is interrupted if changes are made to the policy." The run time depends on the number of blobs and the account request rate. A blob is acted on at most once per evaluation run. See <https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-overview> and <https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-policy-configure>.

Lifecycle rules can include actions for previous versions when blob versioning is enabled. The rule applies only to previous versions, not the current version. See <https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-overview#move-data-based-on-last-accessed-time>.

### Blob versioning

**Blob versioning** automatically maintains previous versions of a blob. When you overwrite or delete a blob, Azure Storage saves the current version as a previous version and creates a new current version. Each version has a unique version ID. You enable blob versioning via the `blobServices/default` resource:

```bicep
param storageAccountName string

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: storageAccountName
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storage
  name: 'default'
  properties: {
    isVersioningEnabled: true
  }
}
```

Blob versioning protects against accidental overwrites and deletes. You can restore a previous version by promoting it to the current version. Versioning is a prerequisite for object replication (taught in A06). See <https://learn.microsoft.com/azure/storage/blobs/versioning-overview>.

Blob versioning incurs storage costs for every version. Use lifecycle management rules to delete old previous versions after a retention period.

### Identity-based access for Azure Files

**Identity-based access** for Azure Files allows you to mount a file share using Microsoft Entra credentials instead of the storage account key. You configure identity-based authentication at the storage account level by setting `azureFilesIdentityBasedAuthentication` in the account properties. This property specifies the directory service type: `AADDS` (Microsoft Entra Domain Services), `AD` (on-premises Active Directory Domain Services integrated with Entra via Microsoft Entra Connect), or `AADKERB` (Microsoft Entra Kerberos). See <https://learn.microsoft.com/azure/storage/files/storage-files-identity-auth-active-directory-enable>.

Deploying the `azureFilesIdentityBasedAuthentication` property in Bicep enables the feature at the account level. However, **mounting the file share with Entra identities requires hybrid identities**: the user or VM must be domain-joined or have a Kerberos ticket issued by Microsoft Entra Kerberos (AADKERB), Microsoft Entra Domain Services (AADDS), or on-premises AD DS. Cloud-only Entra users (users who exist only in Entra ID and are not synced from on-prem AD) cannot mount a file share with Entra authentication unless you use Microsoft Entra Kerberos. This course does not build Microsoft Entra Kerberos, AADDS, or on-prem AD DS integration, so identity-based Files access is taught as a Bicep declaration and an explanation of the mounting requirements, not a hands-on lab. See <https://learn.microsoft.com/azure/storage/files/storage-files-identity-auth-hybrid-identities-enable>.

After enabling identity-based authentication, you assign RBAC roles at the share level to grant permissions. Common roles include **Storage File Data SMB Share Contributor** (read, write, delete), **Storage File Data SMB Share Elevated Contributor** (read, write, delete, modify NTFS ACLs), and **Storage File Data SMB Share Reader** (read-only). The role assignment is a standard `Microsoft.Authorization/roleAssignments` resource (taught in A04). See <https://learn.microsoft.com/azure/storage/files/storage-files-identity-assign-permissions>.

### AzCopy

**AzCopy** is a command-line utility for copying data to and from Azure Storage. It supports blobs, files, and Azure Data Lake Storage Gen2. AzCopy can authenticate with Entra credentials (`azcopy login`), a SAS token, or a storage account key. When you authenticate with Entra, you must have the appropriate RBAC role (such as Storage Blob Data Contributor) to read or write data. See <https://learn.microsoft.com/azure/storage/common/storage-use-azcopy-v10>.

Common AzCopy commands:

- **azcopy login**: authenticate with Entra credentials using device code sign-in.
- **azcopy list**: list blobs in a container or files in a share.
- **azcopy copy**: copy data between local and remote, or between two remote locations.
- **azcopy sync**: synchronize a source and destination (one-way sync, like rsync).

AzCopy is optimized for large data transfers. It automatically splits files into blocks, uploads in parallel, and retries on transient errors.

### Azure Storage Explorer

**Azure Storage Explorer** is a desktop application (Windows, macOS, Linux) for browsing and managing Azure Storage accounts. It provides a graphical interface for uploading, downloading, copying, and deleting blobs and files, managing containers and shares, viewing properties and metadata, and generating SAS tokens. Storage Explorer authenticates with Entra credentials, a storage account key, a SAS token, or an Entra account with RBAC permissions. See <https://learn.microsoft.com/azure/vs-azure-tools-storage-manage-with-storage-explorer>.

Storage Explorer is useful for exploring storage accounts, verifying deployments, and troubleshooting access issues. It is not a replacement for AzCopy or the CLI for scripted or bulk operations, but it is faster than the portal for ad-hoc browsing.

## Worked example: A lifecycle rule that never runs

You create a lifecycle rule that moves blobs to Cool after 30 days. You upload a blob on November 1. On December 2 (31 days later), the blob is still Hot.

This happens because lifecycle management processes objects periodically, not immediately upon crossing the day threshold. The official lifecycle management overview states: "When you add or edit the rules of a lifecycle policy, it can take up to 24 hours for changes to go into effect and for the first execution to start." and "An active policy processes objects periodically, and is interrupted if changes are made to the policy." The run time depends on the number of blobs and the account request rate. See <https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-overview>.

**The plausible wrong reading.** You might expect rules are evaluated continuously or hourly, and that blobs tier immediately upon crossing the threshold. That is not true. Lifecycle management processes objects periodically. For time-sensitive tiering, tier blobs manually.

## Worked example: Soft delete protects the share, snapshots protect the files

You have a file share with soft delete enabled (7-day retention) and a snapshot taken yesterday. Today, a user accidentally deletes the share. The share is soft-deleted and retained for 7 days. During those 7 days, you can undelete the share, and all files and snapshots are restored. If you do not undelete within 7 days, Azure permanently deletes it, along with all snapshots.

Now consider a different scenario: the share exists, but a user deletes a file (not the whole share). The share has a snapshot taken before the file was deleted. You can restore the file by copying it from the snapshot. Soft delete does not help here because the share was not deleted. Snapshots protect individual files; soft delete protects the share itself.

**The plausible wrong reading.** You might expect soft delete to retain individual files. That is not true. Soft delete is share-level: it retains the entire share after deletion. File-level protection comes from snapshots. See <https://learn.microsoft.com/azure/storage/files/storage-files-enable-soft-delete> and <https://learn.microsoft.com/azure/storage/files/storage-snapshots-files>.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| File share vs blob container | A file share is an SMB or NFS share with directory structure and file locks. A blob container is a flat namespace (no directories). File shares support mounting; blob containers are accessed via REST API, SDKs, or tools like AzCopy. |
| File share access tier vs blob access tier | File shares (standard) have TransactionOptimized, Hot, Cool. Blob tiers are Hot, Cool, Archive. Archive is blob-only and requires rehydration before reading. |
| File share soft delete vs blob soft delete | File share soft delete retains the entire share after deletion. Blob soft delete retains individual blobs (or versions/snapshots). Both are independent retention settings. |
| File share snapshots vs blob versioning | Snapshots are point-in-time, read-only copies of a share (incremental, user-initiated). Blob versioning automatically maintains previous versions (automatic). |
| Lifecycle rule evaluation | Lifecycle management processes objects periodically. Policy changes take up to 24 hours to go into effect and for the first execution to start. Run time depends on blob count and request rate. Blobs are not tiered or deleted immediately upon crossing the threshold. |
| tierToCool vs tierToArchive | tierToCool: Cool tier (online, 30-day minimum). tierToArchive: Archive tier (offline, must rehydrate, 180-day minimum). Early deletion charges apply before the minimum. |
| Blob lifecycle actions: baseBlob vs version | `baseBlob` applies to the current version. `version` applies to previous versions (requires blob versioning). A single rule can have both. |
| Identity-based Files: deployment vs mounting | Deploying `azureFilesIdentityBasedAuthentication` enables the feature. Mounting requires hybrid identities (Microsoft Entra Kerberos, AADDS, or on-prem AD DS). Cloud-only users cannot mount without Kerberos. |
| AzCopy vs Storage Explorer | AzCopy is a command-line tool for bulk transfers. Storage Explorer is a desktop GUI for ad-hoc browsing and troubleshooting. |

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
5. **You have blob versioning enabled. A lifecycle rule has an action that deletes previous versions after 90 days. Does this rule delete the current version of the blob or previous versions?**

<details>
<summary>Answers</summary>

1. No. Soft delete protects the share from deletion, not individual files. To restore a file, you must copy it from a snapshot taken before the file was deleted. Snapshots are point-in-time, read-only copies of the share; they protect individual files. See <https://learn.microsoft.com/azure/storage/files/storage-files-enable-soft-delete> and <https://learn.microsoft.com/azure/storage/files/storage-snapshots-files>.
2. No. Lifecycle management processes objects periodically, not immediately upon crossing the day threshold. Policy changes take up to 24 hours to go into effect and for the first execution to start. The blob may still be in the Hot tier on December 2. See <https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-overview>.
3. No. Mounting a file share with Entra credentials requires hybrid identities: the user or VM must be domain-joined or have a Kerberos ticket issued by Microsoft Entra Kerberos (AADKERB), Microsoft Entra Domain Services (AADDS), or on-prem AD DS. If AADDS is not deployed and the user is cloud-only, the mount will fail. Deploying `azureFilesIdentityBasedAuthentication` enables the feature at the account level but does not create the required directory service. See <https://learn.microsoft.com/azure/storage/files/storage-files-identity-auth-hybrid-identities-enable>.
4. The request fails. Archive blobs are offline. You must rehydrate (tier up to Hot or Cool) before reading. Rehydration can take up to 15 hours for standard priority, or less than 1 hour for high priority. See <https://learn.microsoft.com/azure/storage/blobs/access-tiers-overview>.
5. Previous versions only. Lifecycle rules can have separate actions for the current version and for previous versions when blob versioning is enabled. A single rule can have both. See <https://learn.microsoft.com/azure/storage/blobs/lifecycle-management-overview>.

</details>

## Takeaways

- File shares have a quota (1–102400 GiB) and an access tier (TransactionOptimized, Hot, Cool for standard). Premium shares have no access tier. Soft delete protects the share (retention 1–365 days). Snapshots are point-in-time, read-only, incremental copies that protect individual files.
- Blob access tiers (Hot, Cool, Archive) optimize cost and latency. Cool has a 30-day minimum; Archive has a 180-day minimum. Early deletion charges apply before the minimum.
- Lifecycle management processes objects periodically. Policy changes take up to 24 hours to go into effect and for the first execution to start. Run time depends on blob count and request rate. `baseBlob` applies to current version; `version` applies to previous versions (requires versioning).
- Blob versioning maintains previous versions automatically. Use lifecycle rules to delete old previous versions after a retention period.
- Identity-based Files access: deploy `azureFilesIdentityBasedAuthentication` to enable. Mounting requires hybrid identities (Entra Kerberos, AADDS, or AD DS). After enabling, assign RBAC roles at share level.
- AzCopy copies data to/from Azure Storage via CLI. Storage Explorer is a desktop GUI. Use AzCopy for bulk transfers; use Storage Explorer for ad-hoc browsing.

## Exercises

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-file-share-soft-delete | WRITE | S | A file share you can undelete |
| 2 | e02-blob-lifecycle-rule | WRITE | M | Tier and expire old blobs |
| 3 | e03-identity-based-files-access | WRITE | S | Entra access to a file share |
| 4 | e04-lifecycle-outcome | PREDICT | S | Where is this blob in 100 days? |
| 5 | e05-soft-delete-disabled | BUG | S | Undelete that doesn't work |
| 6 | e06-azcopy-and-storage-explorer | CLI, PORTAL | M | AzCopy and Storage Explorer |

## Drills

| # | Folder | Skill |
|---|--------|-------|
| 1 | r01-file-share-snapshot | Snapshot a file share |
| 2 | r02-lifecycle-delete-rule | Expire old blobs with a lifecycle rule |
