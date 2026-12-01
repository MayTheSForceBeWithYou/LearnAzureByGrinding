# C3: Three-tier — App, monitoring, and backup

## Overview

You have learned storage, App Service, monitoring, and backup through units A06–A08, A14, A15, and A16 (A12 background only). This capstone integrates those skills into a small three-tier application **without VMs**: network placement for the data tier, an **F1 Linux App Service** app tier, durable storage behind a VNet firewall, Monitor alerts, and a Backup vault with a blob policy.

Attempt this capstone after completing **A16**. You will write a Bicep deployment that builds an offline-testable application slice the harness can grade. **F1 Linux App Service is mandatory**—no paid plan, no two-tier substitute that drops the free plan.

After this capstone you can:
- Compose network, F1 App Service, and storage pieces into one coherent template without a VM tier
- Attach Monitor alerts (and the action-group pattern from A02/A15) to storage or its dependencies
- Declare a Backup vault and blob policy without enabling a backup instance
- Explain why F1 cannot join the VNet and how the data tier stays protected anyway
- Prefer the offline path: no live `[LAB]` ships, and Backup vault soft delete cannot be turned off in public regions so protected items delay cleanup

## What you will build

A resource-group-scoped Bicep deployment that declares:

1. **VNet, NSGs, and storage firewall for the data tier.** Free-tier App Service has no regional VNet integration, so the app is not placed in the VNet. The VNet, NSGs and storage firewall protect the data tier. Concrete names and CIDRs are exercise-owned—do not invent them here.
2. **An F1 Linux App Service application tier** (mandatory free plan; Linux/`reserved`). **No VMs.** Do not add VNet integration—F1 does not support it.
3. **Durable storage** for application data with course tags, HTTPS-only posture, default-Deny network access, a VNet rule to the data subnet, and a Storage service endpoint on that subnet (A06–A08 patterns).
4. **Azure Monitor** pieces: a Log Analytics workspace, a diagnostic setting, an action group, and a metric alert wired so a failure signal notifies. Stay inside the Analytics Logs **first 5 GB/month free** grant when possible (SPEC 10.7).
5. **Backup**: a Backup vault plus a blob backup policy. Do **not** create a backup instance—protected-instance fees are billed at a monthly rate, prorated by day, never hourly (SPEC 10.7; Backup pricing). Retention days and schedules are exercise-owned—do not invent them in this README.

No Azure Firewall, no VPN Gateway, no ExpressRoute, no Bastion unless a future exercise explicitly opts in with same-day teardown. Site Recovery replication is out of scope for the default C3 path—ASR is free for the instance fee only for the first 31 days, then **$25/month**, while storage/egress/failover compute still bill during the free window (SPEC 10.7).

## Cost (SPEC 10.7 East US)

| Resource | Rate / note | Lab guidance |
|----------|-------------|--------------|
| App Service F1 | **$0.00** | Mandatory app tier; no consumption meter |
| App Service B1 Linux | $0.017/hour | **Optional / out of scope** for the default C3 path—do not use a paid plan |
| Log Analytics / Monitor | First **5 GB/month** Analytics Logs free per billing account; then **$2.30/GB** ingestion; retention **$0.10/GB-month** after included days | Keep labs under the grant; delete the workspace when finished |
| Backup vault + blob policy | No protected-instance meter unless you add a backup instance. Enabling blob protection adds a monthly Azure Blob protected instance (~$10/month East US) plus storage. | Declare vault + policy only; do not enable a backup instance |
| Site Recovery (only if an optional exercise enables it) | Free instance fee **31 days**, then **$25/month**; storage/egress/failover compute still bill | Default off. Never leave replication overnight |
| Standard public IP | $0.005/hour | **Optional / out of scope**—F1 uses the default `*.azurewebsites.net` host; no public IP resource |

**Cheaper path:** F1 only, Monitor under the 5 GB grant, Backup vault + policy without a backup instance. If you protect anything, soft delete delays cleanup (SPEC 10.7). With no backup instance, the vault holds no items. Soft delete cannot be turned off in public regions; no live `[LAB]` ships with this capstone (enhanced soft delete).

## Constraints

- **Offline-testable:** the template must compile, lint clean, pass PSRule, and satisfy structural tests without deploying to Azure. No live `[LAB]` ships with this exercise.
- **Budget gate:** any self-driven deploy assumes the course budget and tagging rules from A02 are already in place.
- **No VMs; F1 mandatory:** App Service F1 Linux + storage (+ network/Monitor/Backup vault and policy). Do not substitute a paid plan or add VMs.
- **No Firewall / VPN / ExpressRoute.**
- **Teardown:** Prefer the offline path—no live `[LAB]` ships. Soft delete cannot be turned off in public regions; if you protect anything, cleanup is delayed. With no backup instance, the vault holds no items. If you deploy yourself anyway, follow soft-delete / purge warnings.

## Verify

From the capstone exercise folder (`capstones/c3-three-tier/e01-three-tier-app/`), run:

```powershell
pwsh -File ../../../scripts/check.ps1
```

The harness compiles the template, checks that it is lint- and PSRule-clean, and verifies the required resources and properties are present. It does not deploy to Azure.

## Acceptance checks

- Network, F1 app, and storage pieces exist; the app is not VNet-integrated; storage uses default Deny plus a VNet rule.
- At least one Monitor alert path (rule + action group) is present when the exercise requires monitoring.
- Backup vault and blob policy match the protected resource kind; no backup instance is declared.
- Offline `check.ps1` / verify-all structural checks pass on the completed template.
- No overnight backup instance or ASR replication; soft delete delays cleanup if you protect anything.

## Hints

There is one hint: compose this from patterns you already wrote in A06–A08 (storage), A14 (App Service; A12 background only), A15 (Monitor), and A16 (Backup vaults and policy). Integration and cost discipline are the work, not inventing each resource type from scratch.

## Related units

- **A06–A08: Storage** — accounts, access, files/blobs for the data tier.
- **A14: App Service** — F1 Linux app tier; A12 is background only.
- **A15: Azure Monitor** — alerts, action groups, optional workspace diagnostics.
- **A16: Backup and Site Recovery** — vault kinds, policy, soft-delete teardown; ASR only if explicitly optional.

## Exercise

The exercise folder is `e01-three-tier-app`. The starter ships in that folder under this capstone.

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-three-tier-app | WRITE | L | Network + F1 Linux App Service + storage firewall + Monitor + Backup vault/blob policy; no VMs; no backup instance |
