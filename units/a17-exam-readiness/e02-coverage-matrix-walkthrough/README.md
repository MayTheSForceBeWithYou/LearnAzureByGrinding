# a17-e02-coverage-matrix-walkthrough `[EXPLAIN]` (M)

## Goal

Walk the official AZ-104 study-guide bullets against this course's coverage matrix and list personal gaps. Write `ANSWER.md`. Do not change `main.bicep`.

The matrix lives in the repo: [`docs/SPEC.md`](../../../docs/SPEC.md) section **5.3 Coverage matrix**. "Primary" is the unit that teaches the bullet. Capstones reuse a unit; they do not replace it.

## Official pages (re-checked 2026-12-01)

- Study guide: <https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-104>
- Certification page: <https://learn.microsoft.com/en-us/credentials/certifications/azure-administrator/>

Open the study guide. Walk **each task bullet** under the five domains. For every bullet, find the matching row in SPEC 5.3 and say whether you can do that work from this course without looking it up.

This exercise does not invent a second matrix. SPEC 5.3 is the course list. The study guide is the official list. If a live bullet is worded differently from SPEC 5.3, record that under the domain heading and still mark a personal gap against the SPEC row that is closest.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Under each domain heading, name every SPEC 5.3 bullet in that table that you **cannot** yet do (unit + how: Bicep, portal/CLI, or both). If you can do every bullet in that domain, write `none`.
- Under **Personal gaps**, list the bullets you will restudy before booking, in priority order, with the primary unit from 5.3.
- Do not invent exam items. Do not invent CLI or portal output. Do not change `main.bicep`.
- No new billable resources. There is no `up.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## Identities and governance`
- `## Storage`
- `## Compute`
- `## Virtual networking`
- `## Monitor and maintain`
- `## Personal gaps`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
