# a08-e05-soft-delete-disabled

## What was wrong
Blob `deleteRetentionPolicy.enabled`, `containerDeleteRetentionPolicy.enabled`, and file `shareDeleteRetentionPolicy.enabled` were all `false`. Undelete cannot work with soft delete off.

## Mechanism
Soft delete is a retention policy on the data-plane service, not a SKU. Enabling each policy (and a retention in days, 1–365) keeps deleted blobs, containers, and shares recoverable until the retention expires. Templates: blob/container policies on `blobServices`; share policy on `fileServices` (`shareDeleteRetentionPolicy`).

## Which tool showed it
Pester (`enables blob soft delete`, `enables container soft delete`, `enables file-share soft delete`). `Azure.Storage.SoftDelete`, `Azure.Storage.ContainerSoftDelete`, and `Azure.Storage.FileShareSoftDelete` are real PSRule rules in 1.47.0 but are **not** in `Azure.Pillar.Security.L1` (Reliability pillar; `FileShareSoftDelete` also requires FileStorage), so they are not in `ExpectDiagnostics`.
