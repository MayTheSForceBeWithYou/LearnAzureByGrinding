# a07-e02-firewall-default-allow `[BUG]` (S)

## Goal

The storage account lists an IP allow rule but still lets everyone in. Find and fix that firewall default. Write `ANSWER.md`.

## Constraints

- The starter compiles. The advertised defect is `networkAcls.defaultAction: 'Allow'` while `ipRules` is non-empty. An allow-list does nothing until the default is `Deny`.
- Keep the IP rule (or an equivalent `ipRules` entry). Keep `allowSharedKeyAccess` false. Do not add a PSRule suppression.
- `Azure.Storage.Firewall` is a real PSRule rule (`properties.networkAcls.defaultAction` equals `deny`) in PSRule.Rules.Azure **1.47.0**, but it is **not** in `Azure.Pillar.Security.L1`. Evidence from the pinned module files: `rules/WAF.Rule.yaml` selects `Azure.WAF/pillar: Security` **and** `Azure.WAF/maturity: L1`; `rules/Azure.Storage.Rule.yaml` puts `Azure.Storage.Firewall` on the Security pillar with **no** `Azure.WAF/maturity: L1` label. The Pester test grades the default action. Do not put `Azure.Storage.Firewall` in `ExpectDiagnostics`.
- After the fix: `defaultAction` is `Deny` and `ipRules` is still present.

Required `ANSWER.md` headings (exact lines):

- `## What was wrong`
- `## Mechanism`
- `## Which tool showed it`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
