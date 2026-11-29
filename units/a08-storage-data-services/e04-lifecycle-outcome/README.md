# a08-e04-lifecycle-outcome `[PREDICT]` (S)

## Goal

Read `fixtures/policy.json` and `fixtures/blobs.md`. Predict the tier or deletion of each blob after the stated age, then write `ANSWER.md`. Do not change the fixtures or `main.bicep`.

Property names (`tierToCool`, `tierToArchive`, `delete`, `daysAfterModificationGreaterThan`, `daysAfterCreationGreaterThan`, `prefixMatch`) are on <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/managementpolicies>.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- For each current base blob, say **Hot**, **Cool**, **Archive**, or **deleted**, and one sentence why (prefix match or not; which threshold fired).
- For the previous version, say whether the `version.delete` action has removed it.
- The policy matches prefix `logs/` only. `data/app.log` is outside that prefix.
- Do not invent portal or CLI output. Do not change the fixtures.

Required `ANSWER.md` headings (exact lines):

- `## logs/app.log at 10 days`
- `## logs/app.log at 45 days`
- `## logs/app.log at 100 days`
- `## logs/app.log at 400 days`
- `## data/app.log at 100 days`
- `## logs/app.log previous version at 20 days`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
