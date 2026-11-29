# a07-e05-read-the-sas `[PREDICT]` (S)

## Goal

Read `fixtures/sas-tokens.md`. Each string is a constructed SAS **query** (no account name, no keys). Predict what each token allows, then write `ANSWER.md`. Do not change the fixture or `main.bicep`.

Field names (`sv`, `sp`, `se`, `st`, `sr`, `sip`, `spr`, `si`, `sig`) are defined on <https://learn.microsoft.com/rest/api/storageservices/create-service-sas>. The `sig` values are fake; these strings cannot authorize anything.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Under **Token A operations**, say which operations `sp` allows and which resource `sr` names.
- Under **Token A expiry**, give the `st`/`se` window.
- Under **Token A IP and protocol**, give the `sip` and `spr` limits.
- Under **Token B policy binding**, say what `si` does (the stored-access-policy identifier). Token B has no `sp`/`se` of its own; those come from the named policy.
- Under **Token C operations**, say which operations `sp` allows, which resource `sr` names, and that `spr=https,http` allows HTTP as well as HTTPS.
- Do not invent portal or CLI output. Do not change the fixture.

Required `ANSWER.md` headings (exact lines):

- `## Token A operations`
- `## Token A expiry`
- `## Token A IP and protocol`
- `## Token B policy binding`
- `## Token C operations`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
