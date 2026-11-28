# Notes

**Why it is correct.** Blob, container, and file-share delete-retention policies are enabled with 7 days. Shared key stays false. No PSRule suppression.

**Numbers / SKUs.** Retention 7 days (1–365). `Azure.Storage.SoftDelete`, `Azure.Storage.ContainerSoftDelete`, and `Azure.Storage.FileShareSoftDelete` are Reliability-pillar rules in 1.47.0, not Security L1, so they are not in `ExpectDiagnostics`. `FileShareSoftDelete` also has `-If { (IsFileStorage) ... }`, so it would not fire on this StorageV2 account.

**Alternatives.** Any retention in 1–365 satisfies the tests.

**The usual mistake.** Listing those Reliability rule ids in `ExpectDiagnostics`, or enabling only blob soft delete.
