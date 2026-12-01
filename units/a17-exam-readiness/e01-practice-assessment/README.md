# a17-e01-practice-assessment `[PORTAL]` (M)

## Goal

Sit Microsoft's AZ-104 practice assessment and record the score the report shows for each official skill area. Write `ANSWER.md`. Do not change `main.bicep`. Do not invent a score.

This unit creates **no** Azure resources. There is no `up.bicep`.

## Official pages (re-checked 2026-12-01)

Use these pages. Do not use third-party dumps.

- Study guide: <https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-104>
- Certification page: <https://learn.microsoft.com/en-us/credentials/certifications/azure-administrator/>
- Practice assessments (AZ-104 is in the list): <https://learn.microsoft.com/en-us/credentials/certifications/practice-assessments-for-microsoft-certifications>
- Current practice assessment: on the certification page, **SIGN IN to AI Skills Navigator** at Microsoft Certified: Azure Administrator Associate, then **Launch the Practice Assessment**. The study guide recommends that experience.
- Legacy Learn assessment, still hosted, **no longer being updated**: <https://aka.ms/AZ104-LearnPA> (resolves to the certification practice-assessment page with `assessmentId=21`). Use it only if the AI Skills Navigator launch is unavailable.
- Exam scoring: <https://learn.microsoft.com/en-us/credentials/certifications/exam-scoring-reports>
- Exam duration: <https://learn.microsoft.com/en-us/credentials/support/exam-duration-exam-experience>
- Renewal: <https://learn.microsoft.com/en-us/credentials/certifications/renew-your-microsoft-certification>
- Exam sandbox (interface demo, not the practice assessment): <https://aka.ms/examdemo>

## Skill areas

The study guide's **Skills at a glance** (Skills measured as of April 17, 2026, fetched 2026-12-01) are the five domains you record:

| Heading | Official domain |
|---|---|
| Identities and governance | Manage Azure identities and governance (20–25%) |
| Storage | Implement and manage storage (15–20%) |
| Compute | Deploy and manage Azure compute resources (20–25%) |
| Virtual networking | Implement and manage virtual networking (15–20%) |
| Monitor and maintain | Monitor and maintain Azure resources (10–15%) |

Copy the figure the practice-assessment report shows for that domain (a bar, a percentage, or a count). If the report does not break a domain out, write `not listed` and what the report did show. Do not guess a number.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Under **Practice assessment used**, name AI Skills Navigator (certification page) or the legacy `aka.ms/AZ104-LearnPA` path, and that you signed in with a personal MSA, not a work account.
- Under each skill-area heading, record the report's figure for that domain, or `not listed`.
- Under **Passing score**, **Duration**, and **Renewal**, copy the official facts from the pages above (not from memory, not from a dump).
- Under **Weakest area**, name the skill area you will study next from this report. If every area is `not listed`, name the domain you missed the most questions in.
- Do not invent CLI, portal, or assessment JSON. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## Practice assessment used`
- `## Identities and governance`
- `## Storage`
- `## Compute`
- `## Virtual networking`
- `## Monitor and maintain`
- `## Passing score`
- `## Duration`
- `## Renewal`
- `## Weakest area`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
