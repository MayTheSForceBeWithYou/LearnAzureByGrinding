# a17-e02-coverage-matrix-walkthrough

Walk is against `docs/SPEC.md` section 5.3 and the study guide fetched 2026-12-01. This model answer is not your personal gap list. After you walk every bullet, replace `none` with any bullet you cannot yet do. One gap is in the course itself, not in you: see Storage.

Study guide: <https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-104>

## Identities and governance
none from the matrix itself. SPEC 5.3 maps create/manage users, groups, licences, external users, and SSPR to A05 (`[PORTAL]` / `[CLI]` / `[EXPLAIN]`); built-in roles, scopes, Policy, and interpret access to A04; locks, tags, resource groups, subscriptions, management groups to A03; costs, budgets, Advisor to A02. A personal gap is a bullet in that table you cannot perform without looking it up.

## Storage
none from the matrix itself, with one course gap. SPEC 5.3 maps account create/redundancy/encryption/object replication to A06; firewalls and VNet rules to A10; SAS, stored access policies, and keys to A07; identity-based access for Azure Files, file shares, containers, Storage Explorer and AzCopy, tiers, snapshots and soft delete for Azure Files, lifecycle, and versioning to A08. The live study guide also lists **Configure soft delete for blobs and containers**. SPEC 5.3 maps it to A08, but A08 currently teaches file-share soft delete only (SPEC 0.3.8 follow-up). Until A08 is extended, treat blob and container soft delete as a personal gap and study it from Learn (<https://learn.microsoft.com/azure/storage/blobs/soft-delete-blob-overview>, <https://learn.microsoft.com/azure/storage/blobs/soft-delete-container-overview>).

## Compute
none from the matrix itself. SPEC 5.3 maps ARM/Bicep interpret, modify, deploy, and export to A00–A02; VMs, encryption at host, disks, sizes, zones, scale sets, and move to A12; ACR/ACI/ACA, portal provision, and container sizing and scaling to A13; App Service plan, app, TLS, DNS, backup, networking, and slots to A14.

## Virtual networking
none from the matrix itself. SPEC 5.3 maps VNets, peering, public IP, UDR, and connectivity to A09; NSG/ASG, effective rules, Bastion, service endpoints, and private endpoints to A10; DNS, load balancer, and load-balancing troubleshoot to A11; Network Watcher overlap with A15.

## Monitor and maintain
none from the matrix itself. SPEC 5.3 maps Monitor metrics, logs, alerts, Insights, and Network Watcher to A15; Recovery Services vault, Backup vault, backup policy, backup/restore, Site Recovery, failover, and backup reports to A16.

## Personal gaps
List every bullet from the five headings that you cannot yet do, with its SPEC 5.3 primary unit, in the order you will restudy them. If those headings are all `none`, write `none` here and book only after e01's weakest area is also closed. Live study-guide wording that differs from a 5.3 cell still maps to that cell's primary unit; do not drop the official bullet.
