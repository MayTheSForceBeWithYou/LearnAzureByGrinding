# a08-e03-identity-based-files-access `[WRITE]` (M)

## Goal

Author a storage account with Entra identity-based authentication for Azure Files, one file share, and a **Storage File Data SMB Share Contributor** assignment to a group.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- The compiled template contains one `Microsoft.Storage/storageAccounts` (`StorageV2`, `Standard_LRS`, `lagb` prefix, course tags, HTTPS, TLS 1.2, no public blobs, `allowSharedKeyAccess` false), `fileServices`, a share, and `Microsoft.Authorization/roleAssignments`.
- Set `properties.azureFilesIdentityBasedAuthentication.directoryServiceOptions`. This starter picks **`AADKERB`** (Microsoft Entra Kerberos). Alternatives: `AADDS` needs Microsoft Entra Domain Services; `AD` needs on-premises AD DS. Template: <https://learn.microsoft.com/azure/templates/microsoft.storage/2025-06-01/storageaccounts> (`AzureFilesIdentityBasedAuthenticationProperties.directoryServiceOptions`). Enablement: <https://learn.microsoft.com/azure/storage/files/storage-files-identity-auth-hybrid-identities-enable>.
- `activeDirectoryProperties` is **required for `AD`** (on-premises AD DS). It is **not required for `AADKERB`**. Same template page (`activeDirectoryProperties`).
- Assign **Storage File Data SMB Share Contributor**, role definition id `0c867c2a-1d8c-454a-a3db-ab2ea1bdc8bb` (tenant-level `/providers/Microsoft.Authorization/roleDefinitions/0c867c2a-1d8c-454a-a3db-ab2ea1bdc8bb`). Confirmed on <https://learn.microsoft.com/azure/role-based-access-control/built-in-roles/storage#storage-file-data-smb-share-contributor>. `principalId` is the `groupObjectId` parameter. `principalType: 'Group'`.
- Role assignment `name = guid(<storage account id>, groupObjectId, <roleDefinitionId>)`. Seed **only** from resource ids and parameters. Do not put a runtime `principalId` (or any other runtime property) in `guid()` — that is BCP120. Do not use `newGuid()`.
- **Deploying this setting is fine. Mounting the share with Entra identities needs identity infrastructure this course does not build** (Entra Kerberos / Domain Services / AD DS, plus a domain-joined or hybrid-joined client). The assignment is the RBAC piece only.
- Do not add a PSRule suppression.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

On the account, `azureFilesIdentityBasedAuthentication: { directoryServiceOptions: 'AADKERB' }`. Child `fileServices/default` and a share. Role assignment `name: guid(storage.id, groupObjectId, '0c867c2a-1d8c-454a-a3db-ab2ea1bdc8bb')`, `scope: storage`, `principalType: 'Group'`, `roleDefinitionId` via `tenantResourceId('Microsoft.Authorization/roleDefinitions', '0c867c2a-1d8c-454a-a3db-ab2ea1bdc8bb')`.

</details>
