# a17-e04-entra-and-portal-review

Fixtures are constructed (all-zero IDs). See `fixtures/NOTE.md`. Portal steps below are the walkthrough, not a live tenant dump.

## Path taken
A05 test tenant. If that tenant is already deleted, write `Learn sandbox + EXPLAIN` and use <https://learn.microsoft.com/training/modules/manage-users-and-groups-in-aad/> instead of creating directory objects.

## expectedEntraTenantId
`fixtures/account-show-entra.json` `tenantId` is `00000000-0000-0000-0000-0000000000aa`, equal to `fixtures/lab-env.json` `expectedEntraTenantId`. Entra-scope `Assert-LabContext` would pass that pin. `fixtures/account-show-personal.json` `tenantId` is `00000000-0000-0000-0000-0000000000bb` (the personal `expectedTenantId`); Entra scope would refuse: work must run in `expectedEntraTenantId`, with `az login --tenant <expectedEntraTenantId> --allow-no-subscriptions`. This exercise does not run `az login`. Source: `scripts/lab/LabGuard.psm1` and SPEC 3.2.

## Personal subscription fixture
`fixtures/account-show-personal.json` matches Resource scope: `tenantId` equals `expectedTenantId` `00000000-0000-0000-0000-0000000000bb`, and `id` equals `expectedSubscriptionId` `00000000-0000-0000-0000-0000000000cc`. That is the directory for the portal review. Switch to it with Directories + subscriptions in the portal header (SPEC 3.2).

## Entra walkthrough
In the Azure portal, confirm the header directory is the disposable A05 test tenant. Microsoft Entra ID → Users, then Groups. List what A05 left (do not create users, groups, guests, or licences). Free covers listing cloud users and groups: <https://learn.microsoft.com/entra/fundamentals/licensing>. On Path B, explain create-and-manage users and groups from the Learn module; that module states the Azure Sandbox does not allow creating new Microsoft Entra directories.

## Portal review
Switch to the personal Default Directory. Open Cost Management + Billing (A02 budget), Advisor (Cost recommendations), and Resource groups. Filter or scan for tag `course=LearnAzureByGrinding`. Name what you see, or `none` if the subscription has no course leftovers. Do not deploy.

## No new billable resources
None created. A17 has no `up.bicep`. If you created a resource by mistake, delete its resource group the same day (`scripts/lab/lab-down.ps1` from that lab folder, or delete the group in the portal) and run `scripts/lab/lab-sweep.ps1`.
