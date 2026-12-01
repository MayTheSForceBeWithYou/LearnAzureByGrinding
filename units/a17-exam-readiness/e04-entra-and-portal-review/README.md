# a17-e04-entra-and-portal-review `[PORTAL]` `[CLI]` (M)

## Goal

Review Microsoft Entra in the **A05 disposable test tenant**, then review the **personal** subscription in the portal. Record both in `ANSWER.md`. Do not change `main.bicep`. Create **no** new billable Azure resources. There is no `up.bicep`.

If you already deleted the A05 test tenant, skip live Entra work: use the Microsoft Learn module below as a sandbox / EXPLAIN path only.

## Tenants

Two directories, never a work tenant (SPEC 3.2 and A17):

| Work | Directory | Pin in `.lab-env.json` |
|---|---|---|
| Entra review (users, groups, guests) | A05 test tenant | `expectedEntraTenantId` |
| Portal review of Azure resources | Personal Default Directory + its subscription | `expectedTenantId` and `expectedSubscriptionId` |

In the portal, use **Directories + subscriptions** (header filter) to switch. For A05 and this Entra walkthrough, the active tenant must match `expectedEntraTenantId`. Resource labs, and this portal review, use the personal tenant.

`scripts/lab/LabGuard.psm1` `Assert-LabContext -Scope Entra` **refuses** when `az account show` `tenantId` is not `expectedEntraTenantId`. The refusal text is: Entra-scope work must run in `expectedEntraTenantId`; run `az login --tenant <expectedEntraTenantId> --allow-no-subscriptions`. This exercise never runs `az login`, `Connect-AzAccount`, `Connect-MgGraph`, or `az account set`. Compare the constructed fixtures instead.

Sources: <https://learn.microsoft.com/entra/fundamentals/create-new-tenant> (create / switch tenants) and SPEC 3.2.

## Fixtures (CLI, offline)

`fixtures/lab-env.json`, `fixtures/account-show-entra.json`, and `fixtures/account-show-personal.json` are constructed (all-zero IDs; see `fixtures/NOTE.md`). They imitate `.lab-env.json` and `az account show`. Command reference: <https://learn.microsoft.com/cli/azure/account#az-account-show>.

## Path A — A05 test tenant still exists

1. Confirm the portal directory is the test tenant, not Default Directory and not a work tenant.
2. Microsoft Entra ID → Users and Groups. List what is there from A05 (do not create users, groups, guests, or licences). Free covers listing cloud users and groups: <https://learn.microsoft.com/entra/fundamentals/licensing>.
3. Switch back to the personal Default Directory. Open Cost Management + Billing, Advisor, and resource groups. Look for course tag `course=LearnAzureByGrinding`. Do not deploy.

## Path B — test tenant already deleted (Learn sandbox + EXPLAIN)

Do **not** recreate a tenant for this exercise. Open the Learn module and explain from it; do not create directory objects:

- <https://learn.microsoft.com/training/modules/manage-users-and-groups-in-aad/>

That module states the Azure Sandbox does not allow you to create new Microsoft Entra directories. Treat Path B as `[EXPLAIN]` for Entra. Still do the personal-subscription portal review (Path A step 3).

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Under **Path taken**, write `A05 test tenant` or `Learn sandbox + EXPLAIN`.
- Under **expectedEntraTenantId**, say which fixture would pass Entra scope (`account-show-entra.json`: `tenantId` equals `expectedEntraTenantId`) and that `account-show-personal.json` would refuse Entra scope. Quote the LabGuard refusal idea (must run in `expectedEntraTenantId`).
- Under **Personal subscription fixture**, say `account-show-personal.json` matches Resource scope (`tenantId` = `expectedTenantId`, `id` = `expectedSubscriptionId`) and would be the directory for the portal review.
- Under **Entra walkthrough**, name the blades you used in the test tenant, or the Learn module sections you used on Path B. Do not paste Graph JSON. Do not paste a real UPN.
- Under **Portal review**, name Cost Management, Advisor, and at least one resource group (or `none` if the personal subscription is empty). Stay in the personal directory.
- Under **No new billable resources**, state that you created none (or that you deleted anything you created by mistake the same day).
- Do not invent CLI JSON beyond the fixtures. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## Path taken`
- `## expectedEntraTenantId`
- `## Personal subscription fixture`
- `## Entra walkthrough`
- `## Portal review`
- `## No new billable resources`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
