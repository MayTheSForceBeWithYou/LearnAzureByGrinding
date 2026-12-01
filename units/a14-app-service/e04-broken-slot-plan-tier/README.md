# a14-e04-broken-slot-plan-tier `[BUG]` (S)

## Goal

App `app-a14e04-*` declares slot `staging` on a plan whose SKU does not support slots. Fix the plan so the slot is allowed, keep the app and the slot, and explain the defect in `ANSWER.md`.

## Constraints

- Keep one Linux plan, one app `app-a14e04-*`, and the `staging` slot.
- Deployment slots require **Standard, Premium, or Isolated**. They are not available on Free or Basic. Source: <https://learn.microsoft.com/azure/app-service/deploy-staging-slots> ("This approach is available if you run in the Standard, Premium, or Isolated tier of an App Service plan") and <https://learn.microsoft.com/azure/azure-resource-manager/management/azure-subscription-service-limits> (Staging slots per app: empty on Free / Shared / Basic; **5** on Standard).
- The compiled template is valid Bicep; Azure rejects the slot at deploy time on F1/B1. Graded in Pester. Do not add a PSRule suppression.
- Keep HTTPS, TLS 1.2, FtpsOnly, and `identity.type: 'SystemAssigned'`.
- `ANSWER.md` uses the headings below.

Required `ANSWER.md` headings (exact lines):

- `## What was wrong`
- `## Mechanism`
- `## Which tool showed it`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
