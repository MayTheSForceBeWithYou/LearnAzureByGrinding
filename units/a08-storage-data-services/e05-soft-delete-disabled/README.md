# a08-e05-soft-delete-disabled `[BUG]` (S)

## Goal

Blob, container, and file-share soft delete are turned off, so undelete cannot work. Find and fix those three settings. Write `ANSWER.md`.

## Constraints

- The starter compiles. The advertised defects are `deleteRetentionPolicy.enabled: false`, `containerDeleteRetentionPolicy.enabled: false`, and `shareDeleteRetentionPolicy.enabled: false`.
- Keep `allowSharedKeyAccess` false. Do not add a PSRule suppression.
- `Azure.Storage.SoftDelete`, `Azure.Storage.ContainerSoftDelete`, and `Azure.Storage.FileShareSoftDelete` are real PSRule rules in PSRule.Rules.Azure **1.47.0**, but they are **not** in `Azure.Pillar.Security.L1`. Evidence from the pinned module files: `rules/WAF.Rule.yaml` selects `Azure.WAF/pillar: Security` **and** `Azure.WAF/maturity: L1`; `rules/Azure.Storage.Rule.ps1` tags all three rules `Azure.WAF/pillar: Reliability` with **no** `Azure.WAF/maturity: L1` label. `Azure.Storage.FileShareSoftDelete` also has `-If { (IsFileStorage) ... }`, so it would not fire on this `StorageV2` account even outside L1. The Pester tests grade the three `enabled` flags. Do not put those rule ids in `ExpectDiagnostics`.
- After the fix: all three `enabled` values are true (a retention in days is allowed).

Required `ANSWER.md` headings (exact lines):

- `## What was wrong`
- `## Mechanism`
- `## Which tool showed it`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
