# Notes

**Why it is correct.** StorageV2 with `azureFilesIdentityBasedAuthentication.directoryServiceOptions: 'AADKERB'` and no `activeDirectoryProperties`. One share. Storage File Data SMB Share Contributor `0c867c2a-1d8c-454a-a3db-ab2ea1bdc8bb` via `tenantResourceId`. Assignment name `guid(storage.id, groupObjectId, roleId)` — param, not a runtime `principalId` (BCP120). `principalType: 'Group'`. `tags: tags`.

**Numbers / SKUs.** Role GUID confirmed on <https://learn.microsoft.com/azure/role-based-access-control/built-in-roles/storage#storage-file-data-smb-share-contributor>. `directoryServiceOptions` enum `AADKERB` / `AADDS` / `AD` / `None`: <https://learn.microsoft.com/azure/templates/microsoft.storage/2025-06-01/storageaccounts>. Fake default group id `00000000-0000-0000-0000-0000000000cc`.

**Alternatives.** `AADDS` needs Domain Services; `AD` needs `activeDirectoryProperties`. Mounting still needs identity infrastructure this course does not build.

**The usual mistake.** `subscriptionResourceId` vs `tenantResourceId` is fine for this built-in at resource-group scope if the full id is right; putting `identity.properties.principalId` (or any runtime property) in `guid()` is BCP120. `newGuid()` is not idempotent.
