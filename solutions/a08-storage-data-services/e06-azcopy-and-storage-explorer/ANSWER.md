# a08-e06-azcopy-and-storage-explorer

Portal steps below are the student motion, not a live capture. Do not invent Storage Explorer output. AzCopy uses Entra (`AZCOPY_AUTO_LOGIN_TYPE=AZCLI`); the identity needs Storage Blob Data Contributor (`ba92f5b4-2d11-453d-a403-e96b0029c9fe`). Sources: <https://learn.microsoft.com/azure/storage/common/storage-use-azcopy-authorize-azure-active-directory> and <https://learn.microsoft.com/azure/role-based-access-control/built-in-roles/storage#storage-blob-data-contributor>.

## Storage Explorer sign-in
Sign in to Storage Explorer with the same Microsoft Entra identity used for Azure CLI / AzCopy (the personal MSA tenant for resource labs, not a work tenant). Do not paste an account key or a SAS into Explorer for this exercise.

## Account you opened
Open the StorageV2 account you are copying from (or the destination). Course accounts keep `allowSharedKeyAccess: false`, so Explorer must use Entra data-plane RBAC, not keys.

## What you listed
List a blob container (for example `lab`) and confirm the objects you copied with AzCopy appear there. That is the portal confirmation that the recursive copy landed.
