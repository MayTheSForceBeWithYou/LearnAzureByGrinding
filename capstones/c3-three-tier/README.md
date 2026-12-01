# C3: Three-tier — App, monitoring, and backup

## Overview

You have learned storage, App Service, monitoring, and backup through units A06–A08, A14, A15, and A16 (A12 only as background). This capstone integrates those skills into a small three-tier (or two-tier) application: network placement, an **App Service** app tier, durable storage, Monitor alerts, and a backup policy—**no VMs by default**.

Attempt this capstone after completing **A16**. You will write a Bicep deployment that builds an offline-testable application slice the harness can grade. Prefer App Service **F1** when constraints allow; move to a paid plan only when the exercise requires a feature F1 cannot host, and tear that plan down the same day.

After this capstone you can:
- Compose network, App Service, and storage pieces into one coherent template without a default VM tier
- Attach Monitor alerts (and the action-group pattern from A02/A15) to the app or its dependencies
- Declare a backup policy appropriate to the vault kind the protected resource needs
- Choose a two-tier shape when a third tier would violate the course cost rules
- Tear the lab down the same day, including Monitor and Backup soft-delete purge warnings

## What you will build

A resource-group-scoped Bicep deployment that declares:

1. **Network placement** for the app—subnets and NSG association patterns from A09–A10 as the exercise requires. Concrete CIDRs are exercise-owned placeholders; do not copy lesson CIDRs from A09/C2.
2. **An App Service application tier** (prefer F1 when the constraints allow). **No VMs by default.** If the exercise allows a two-tier shape (app + data) instead of a full three-tier, document that choice where the exercise asks.
3. **Durable storage** for application data (storage account and/or file/blob surface from A06–A08) with course tags and HTTPS-only posture the unit already taught.
4. **Azure Monitor** pieces: at least one alert rule and an action group wired so a failure signal notifies; diagnostic settings to a small Log Analytics workspace only if the exercise requires log collection. Stay inside the Analytics Logs **first 5 GB/month free** grant when possible (SPEC 10.7).
5. **Backup**: a vault kind that matches the protected resource, plus a backup policy. Do not enable protection and walk away—protected-instance fees are **monthly**, not hourly (SPEC 10.7; Backup pricing). Retention days and schedules are exercise-owned—do not invent them in this README.

No Azure Firewall, no VPN Gateway, no ExpressRoute, no Bastion unless a future exercise explicitly opts in with same-day teardown. Site Recovery replication is out of scope for the default C3 path—ASR is free for the instance fee only for the first 31 days, then **$25/month**, while storage/egress/failover compute still bill during the free window (SPEC 10.7).

## Cost (SPEC 10.7 East US)

| Resource | Rate / note | Lab guidance |
|----------|-------------|--------------|
| App Service F1 | **$0.00** | Prefer for the default app tier |
| App Service B1 Linux (if required) | $0.017/hour | **~$0.03** for 2 hours; empty plan still bills—delete the plan |
| Log Analytics / Monitor | First **5 GB/month** Analytics Logs free per billing account; then **$2.30/GB** ingestion; retention **$0.10/GB-month** after included days | Keep labs under the grant; delete the workspace when finished |
| Recovery Services / Backup (VM protected instance) | **~$10/month** instance meter (Retail API East US) + LRS storage **$0.0224/GB-month** | Monthly meter—not "two-hour pennies." Soft-delete purge before vault delete |
| Site Recovery (only if an optional exercise enables it) | Free instance fee **31 days**, then **$25/month**; storage/egress/failover compute still bill | Default off. Never leave replication overnight |
| Standard public IP (if any) | $0.005/hour | Bills until the IP resource is deleted |

**Cheaper path:** F1 (or no App Service plan beyond what the exercise requires), no public IP unless required, Monitor under the 5 GB grant, backup protection enabled only long enough to satisfy the exercise then removed with purge. Soft-delete on backup items means deleting a vault/items does **not** free the vault immediately—follow `lab-down` purge warnings (SPEC 10.7; soft-delete FAQ).

## Constraints

- **Offline-testable:** the template must compile, lint clean, pass PSRule, and satisfy structural tests without deploying to Azure unless you opt into a live lab path the exercise documents.
- **Budget gate:** any live deploy assumes the course budget and tagging rules from A02 are already in place.
- **No VMs by default:** App Service + storage (+ network/Monitor/backup). Two-tier is allowed when the exercise says so; do not add VMs unless constraints explicitly require them.
- **No Firewall / VPN / ExpressRoute.**
- **Teardown:** delete the lab resource group the same day (`lab-down` when the exercise ships it). Print and follow soft-delete / purge warnings for Recovery Services vaults, backup items, and Key Vaults if present. Leftover protected instances, paid App Service plans, public IPs, or ASR replication are how a short lab becomes a monthly bill.

## Verify

From the capstone exercise folder (`capstones/c3-three-tier/e01-three-tier-app/`), run:

```powershell
pwsh -File ../../../scripts/check.ps1
```

The harness compiles the template, checks that it is lint- and PSRule-clean, and verifies the required resources and properties are present. It does not deploy to Azure unless you run a documented `lab-up` path separately.

## Acceptance checks

- Network, app/compute, and storage pieces exist and compose without overlapping the out-of-scope services listed above.
- At least one Monitor alert path (rule + action group) is present when the exercise requires monitoring.
- Vault kind and backup policy match the protected resource; live protection is torn down with purge warnings followed.
- Offline `check.ps1` / verify-all structural checks pass on the completed template.
- Same-day teardown for any live path; no overnight Backup protection or ASR replication.

## Hints

There is one hint: compose this from patterns you already wrote in A06–A08 (storage), A12 or A14 (compute/App Service), A15 (Monitor), and A16 (vaults and policy). Integration and cost discipline are the work, not inventing each resource type from scratch.

## Related units

- **A06–A08: Storage** — accounts, access, files/blobs for the data tier.
- **A14: App Service** — app tier (F1 by default when allowed); A12 is background only unless an exercise explicitly adds VMs.
- **A15: Azure Monitor** — alerts, action groups, optional workspace diagnostics.
- **A16: Backup and Site Recovery** — vault kinds, policy, soft-delete teardown; ASR only if explicitly optional.

## Exercise

The exercise folder is `e01-three-tier-app`. The starter ships in that folder under this capstone.

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-three-tier-app | WRITE | L | Network + App Service (+ optional two-tier) + storage + Monitor alerts + backup policy; no VMs by default |
