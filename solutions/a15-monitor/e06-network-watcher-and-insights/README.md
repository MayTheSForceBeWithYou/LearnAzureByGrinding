# a15-e06-network-watcher-and-insights `[PORTAL]` `[CLI]` (S)

## Goal

Read a metric chart, open Insights for VMs / storage / networks, and walk Network Watcher plus Connection Monitor against a **lab network from an earlier unit**. Record what you did in `ANSWER.md`. Do not change `main.bicep`. Do **not** create new billable resources by default.

Use only names that already exist in this course as **references** (see `fixtures/lab-refs.json`): `lagb-vnet`, `lagb-vnet-hub` / `lagb-vnet-spoke`, `lagb-vnet-app`, `lagb-vnet-bastion`, `vm-a12e01-linux`, `lagb-c2-hub` / `lagb-c2-spoke1` / `lagb-c2-spoke2`. If those labs are already torn down, write the blades and CLI commands from Learn; do not deploy a replacement VNet or VM for this exercise.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each. Do not invent CLI or portal JSON. Do not change `main.bicep`.
- **Metric chart.** Azure Monitor metrics explorer: Monitor → Metrics, or the Metrics blade on a resource. Scope a storage account or VM that already exists. Plot one platform metric (storage `Transactions` Total, or VM host `Percentage CPU`). Default chart window is the last 24 hours; most metrics are stored 93 days; a single chart query is capped at 30 days. Source: <https://learn.microsoft.com/azure/azure-monitor/essentials/metrics-getting-started> (Create a metric chart; Configure the time range).
- **VM Insights.** Monitor → Insights → Virtual Machines, or the Monitor / Insights blade on `vm-a12e01-linux`. Host metrics (CPU, network, disk I/O) are collected automatically at **no cost**. Guest / enhanced monitoring installs Azure Monitor agent and is **optional**; skip it on the default path (guest logs ingest into a workspace). Sources: <https://learn.microsoft.com/azure/azure-monitor/insights/insights-overview> (Azure VM Insights), <https://learn.microsoft.com/azure/azure-monitor/vm/vminsights-overview> (Enable enhanced monitoring; host vs guest).
- **Storage Insights.** Monitor → Insights → Storage Accounts, or Insights on a storage account (e01 `lagba15e01*` if it is still deployed). No extra enablement: storage platform metrics are collected by default; access to the workbook is not billed. Source: <https://learn.microsoft.com/azure/storage/common/storage-insights-overview> (Introduction; "There is no charge to access this feature").
- **Network Insights.** Monitor → Insights → Networks. Topology, health, and metrics for deployed network resources with **no extra configuration**. Source: <https://learn.microsoft.com/azure/azure-monitor/insights/network-insights-overview> (opening paragraph; Topology).
- **Network Watcher.** Creating or updating a VNet automatically enables Network Watcher in that region. Automatic enablement has **no associated charge**. Network Watcher is IaaS (VMs, VNets); it is not a PaaS web-analytics tool. Source: <https://learn.microsoft.com/azure/network-watcher/network-watcher-overview> (note on automatic enablement; first paragraph).
- **Connection Monitor.** Optional. Default path: open Network Watcher → Connection monitor and read the blade; do **not** create a monitor. A test is one source × destination × test configuration. Sources need the Network Watcher Agent VM extension; destinations can be a VM, FQDN, URL, or IP. Connection monitor (classic) is deprecated. If you opt in, target an existing A09/A10/C2 VNet and an existing A12 VM only, stay inside the **10 tests/month** free grant, then delete the monitor the same day. Sources: <https://learn.microsoft.com/azure/network-watcher/connection-monitor-overview> (entities; Monitoring agents; classic deprecated).
- **Ad-hoc KQL.** Log Analytics: Logs on a workspace from e01/e03 (if still deployed) or Azure Monitor → Logs. KQL mode. Query table `StorageBlobLogs` (resource-specific blob logs from e01). Empty results are valid if nothing was ingested. Source: <https://learn.microsoft.com/azure/azure-monitor/logs/log-analytics-overview> (KQL mode).
- **CLI.** Command shapes only (no invented JSON): `az network watcher list`; `az network watcher show-topology -g <rg>`; `az network watcher connection-monitor list -l <region>`. References: <https://learn.microsoft.com/cli/azure/network/watcher#az-network-watcher-list>, <https://learn.microsoft.com/cli/azure/network/watcher#az-network-watcher-show-topology>, <https://learn.microsoft.com/cli/azure/network/watcher/connection-monitor#az-network-watcher-connection-monitor-list>. Live `az` is optional and never CI.

Required `ANSWER.md` headings (exact lines):

- `## Metric chart`
- `## VM Insights`
- `## Storage Insights`
- `## Network Insights`
- `## Network Watcher`
- `## Connection Monitor`
- `## Ad-hoc KQL`
- `## CLI commands`
- `## Cost`

## Cost facts (East US, USD)

Retail Prices API queried **2026-12-01 19:18:50 UTC** (`currencyCode=USD`). Official pages: [Azure Monitor](https://azure.microsoft.com/pricing/details/monitor/), [Network Watcher](https://azure.microsoft.com/pricing/details/network-watcher/).

| What | `$filter` (plus `armRegionName eq 'eastus'`) | Meter used | Rate |
|---|---|---|---|
| Analytics Logs ingestion | `serviceName eq 'Log Analytics' and meterName eq 'Analytics Logs Data Ingestion'` | Analytics Logs Data Ingestion | **$0.00 / GB** for the first 5 GB/month; then **$2.30 / GB** (`tierMinimumUnits` 5) |
| Analytics Logs retention | `serviceName eq 'Log Analytics' and meterName eq 'Analytics Logs Data Retention'` | Analytics Logs Data Retention | **$0.10 / GB-month** after the included period |
| Connection Monitor tests | `serviceName eq 'Network Watcher' and meterName eq 'Standard Connection Monitor Test'` | Standard Connection Monitor Test | **$0.00** for the first 10 tests/month; then **$0.30** per test (`tierMinimumUnits` 10) |
| Network diagnostic checks (includes topology) | `serviceName eq 'Network Watcher' and meterName eq 'Standard Diagnostic Tool API'` | Standard Diagnostic Tool API | **$0.00** for the first 1,000 checks/month; then **$0.001** per check (`tierMinimumUnits` 1000) |

Network Watcher itself is free to have enabled. Default path (read charts / Insights / Watcher blades, no Connection Monitor create, no guest VM Insights, no new VNet/VM) is **$0**. Optional Connection Monitor: stay at or under 10 tests this month, then delete. Tear any leftover workspace from e01/e03 when the unit is finished.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
