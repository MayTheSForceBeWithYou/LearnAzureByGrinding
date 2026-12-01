# a15-e06-network-watcher-and-insights

No live capture. Names below are course references from `fixtures/lab-refs.json`, not a new lab.

## Metric chart
Open Monitor → Metrics (metrics explorer), or Metrics on an existing storage account / VM. Scope the resource, pick metric `Transactions` (storage, aggregation Total) or host `Percentage CPU` (VM). Default window is the last 24 hours; most metrics are stored 93 days; one chart query is at most 30 days. Source: <https://learn.microsoft.com/azure/azure-monitor/essentials/metrics-getting-started>.

## VM Insights
Monitor → Insights → Virtual Machines, or Monitor on `vm-a12e01-linux` if that A12 VM is still deployed. Host metrics (CPU, network, disk) are collected automatically at no cost. Do not enable guest / enhanced monitoring on the default path (that installs Azure Monitor agent and can ingest guest logs). Sources: <https://learn.microsoft.com/azure/azure-monitor/insights/insights-overview>, <https://learn.microsoft.com/azure/azure-monitor/vm/vminsights-overview>.

## Storage Insights
Monitor → Insights → Storage Accounts, or Insights on a storage account from e01 (`lagba15e01*`) if it is still deployed. No extra enablement; platform metrics are already collected; the workbook itself is not billed. Source: <https://learn.microsoft.com/azure/storage/common/storage-insights-overview>.

## Network Insights
Monitor → Insights → Networks. Topology, health, and metrics for deployed VNets with no extra configuration. Prefer an existing A09/A10/C2 name (`lagb-vnet`, `lagb-vnet-hub` / `lagb-vnet-spoke`, `lagb-c2-hub`) if still present. Source: <https://learn.microsoft.com/azure/azure-monitor/insights/network-insights-overview>.

## Network Watcher
Creating or updating a VNet auto-enables Network Watcher in that region with no associated charge. It is an IaaS tool (VMs, VNets), not PaaS web analytics. Open Network Watcher in the portal for the region of `lagb-vnet` / `lagb-c2-hub`. Source: <https://learn.microsoft.com/azure/network-watcher/network-watcher-overview>.

## Connection Monitor
Default path: open Network Watcher → Connection monitor and read the blade. Do not create a monitor. Connection monitor (classic) is deprecated. A test is one source × destination × test configuration; sources need the Network Watcher Agent VM extension. Optional create against an existing A12 VM and A09/A10/C2 VNet stays inside 10 tests/month, then delete the same day. Source: <https://learn.microsoft.com/azure/network-watcher/connection-monitor-overview>.

## Ad-hoc KQL
Logs on workspace `lagb-a15e01-logs` or `lagb-a15e03-logs` (if still deployed), KQL mode. Query `StorageBlobLogs | where Category == "StorageRead"`. Empty results are valid when nothing was ingested. Source: <https://learn.microsoft.com/azure/azure-monitor/logs/log-analytics-overview>.

## CLI commands
Shapes only; no invented JSON:

`az network watcher list`

`az network watcher show-topology -g <rg>`

`az network watcher connection-monitor list -l eastus`

References: <https://learn.microsoft.com/cli/azure/network/watcher#az-network-watcher-list>, <https://learn.microsoft.com/cli/azure/network/watcher#az-network-watcher-show-topology>, <https://learn.microsoft.com/cli/azure/network/watcher/connection-monitor#az-network-watcher-connection-monitor-list>.

## Cost
Default path is **$0** (read charts / Insights / Watcher; no Connection Monitor create; no guest VM Insights; no new VNet/VM). Analytics Logs ingestion **$0.00/GB** for the first 5 GB/month then **$2.30/GB**; retention **$0.10/GB-month**. Connection Monitor tests **$0.00** for the first 10/month then **$0.30/test**. Diagnostic Tool API (topology) **$0.00** for the first 1,000 checks/month then **$0.001/check**. Retail Prices API, East US, USD, 2026-12-01 19:18:50 UTC. Official pages: [Azure Monitor](https://azure.microsoft.com/pricing/details/monitor/), [Network Watcher](https://azure.microsoft.com/pricing/details/network-watcher/).
