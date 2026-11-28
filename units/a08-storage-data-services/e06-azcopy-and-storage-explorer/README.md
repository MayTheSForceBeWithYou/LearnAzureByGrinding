# a08-e06-azcopy-and-storage-explorer `[CLI]` `[PORTAL]` (S)

## Goal

Fill in `Invoke-AzCopyRecursiveCopy` so it copies a blob prefix with AzCopy using **Entra authentication only**. Record what you did in Storage Explorer under the required headings. Write `ANSWER.md`.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- Call `Assert-LabContext -Scope Resource -LabEnv $LabEnv` **before** AzCopy. Never `az login`, `Connect-AzAccount`, `Connect-MgGraph`, or `az account set`.
- Run `azcopy copy <source> <destination> --recursive`. Command reference: <https://learn.microsoft.com/azure/storage/common/storage-use-azcopy-blobs-copy> (section **Copy a directory** / `--recursive`).
- Authenticate AzCopy with Entra ID, not an account key and not a SAS. Two supported ways, both on <https://learn.microsoft.com/azure/storage/common/storage-use-azcopy-authorize-azure-active-directory>:
  - Interactive: `azcopy login`.
  - Auto-login from an existing Azure CLI session: set `AZCOPY_AUTO_LOGIN_TYPE=AZCLI` (this exercise grades that environment variable, because tests are non-interactive).
- The identity AzCopy uses needs **Storage Blob Data Contributor** at container or account scope (data-plane; Reader on the account is not enough to upload/download). Same authorize page, section **Verify your Azure role**. Role id `ba92f5b4-2d11-453d-a403-e96b0029c9fe`: <https://learn.microsoft.com/azure/role-based-access-control/built-in-roles/storage#storage-blob-data-contributor>.
- Do not put `sig=`, an account key, or a SAS token on the source or destination URL.
- Tests mock `azcopy` and `Assert-LabContext`. Live AzCopy is optional, student-run, never CI. Course accounts keep `allowSharedKeyAccess: false`; Entra data-plane RBAC is the path that matches that default.
- Storage Explorer: sign in with the same Entra identity, open the account, list a container. Headings below are graded; quality of prose is not.

Required `ANSWER.md` headings (exact lines):

- `## Storage Explorer sign-in`
- `## Account you opened`
- `## What you listed`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

`Assert-LabContext -Scope Resource -LabEnv $LabEnv` first. `$env:AZCOPY_AUTO_LOGIN_TYPE = 'AZCLI'`. Then `azcopy copy $Source $Destination --recursive`.

</details>
