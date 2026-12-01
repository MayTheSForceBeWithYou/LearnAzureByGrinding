This folder is **constructed**, not a live capture.

- Tenant and subscription IDs use the all-zero GUID form `00000000-0000-0000-0000-000000000000` with a distinct last block per pin (`aa` Entra test tenant, `bb` personal tenant, `cc` personal subscription).
- `lab-env.json` imitates a gitignored `.lab-env.json` (see `.lab-env.example.json`).
- `account-show-entra.json` imitates `az account show` with `tenantId` equal to `expectedEntraTenantId` (Entra scope would pass the pin). Subscription id `dd` is not the personal subscription pin.
- `account-show-personal.json` imitates `az account show` with `tenantId` equal to `expectedTenantId` and `id` equal to `expectedSubscriptionId` (Resource scope would pass; Entra scope would refuse).
- No `az` command was run against Azure to produce these files.
