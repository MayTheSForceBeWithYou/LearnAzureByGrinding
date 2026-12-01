# A15: Azure Monitor, Insights, and Network Watcher

## Advance organizer

You have deployed networks, compute, and apps. This unit teaches Azure Monitor as the course's observability surface: metrics versus logs, a Log Analytics workspace, diagnostic settings, alert rules with action groups and alert processing rules, Azure Monitor Insights for VMs/storage/networks, and Network Watcher / Connection Monitor on a lab network from earlier units. After this unit you can emit diagnostics from Bicep, wire an alert to an action group, read a metric chart, run a KQL query, and use Network Watcher without inventing portal output.

You must already know: **A00**, **A01**, **A02** (action groups already appeared on a budget), **A09**, and **A12** or **A14** enough to have something worth monitoring.

After this unit you can:
- Declare a Log Analytics workspace and name what ingestion costs inside the free grant
- Attach diagnostic settings so platform logs and metrics reach a workspace (or storage / Event Hubs)
- Create a metric or log alert rule, an action group, and an alert processing rule in Bicep
- Interpret Insights blades for VMs, storage, and networks in the portal
- Use Network Watcher diagnostics and Connection Monitor on a lab VNet
- Tear the workspace down when the unit is finished

## Foundations

### Metrics, logs, and the workspace

"Azure Monitor is Microsoft's unified observability service for collecting, analyzing, and acting on telemetry from cloud and hybrid environments." Source: <https://learn.microsoft.com/azure/azure-monitor/overview>. Platform **metrics** are time-series numbers Azure emits for a resource. **Logs** are records you query with Kusto Query Language (KQL). A **Log Analytics workspace** is the store for those logs: "A Log Analytics workspace is a data store into which you can collect any type of log data from all of your Azure and non-Azure resources and applications." Source: <https://learn.microsoft.com/azure/azure-monitor/logs/log-analytics-workspace-overview>. "There's no direct cost for creating or maintaining a workspace." "You're charged for the data you ingest into the workspace and for data retention" (Learn continues with table-plan wording on the same page). Same source.

```bicep
param location string = resourceGroup().location
// Placeholder values; the exercise uses its own.
param workspaceSkuName string
param workspaceRetentionDays int

resource law 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'lagblawmonkdemo'
  location: location
  properties: {
    sku: {
      name: workspaceSkuName
    }
    retentionInDays: workspaceRetentionDays
  }
}
```

**Cost (SPEC 10.7 East US):** Analytics Logs ingestion **$2.30/GB**; retention **$0.10/GB-month** after the included period (typically 31 days). **First 5 GB/month Analytics Logs ingestion is free per billing account.** A typical lab under that grant is **$0**. Ingestion beyond the grant is an optional costly path—tear the workspace down when finished. Cite [Azure Monitor pricing](https://azure.microsoft.com/pricing/details/monitor/): "The first 5 GB/month per billing account in this tier are free."

### Diagnostic settings

"You can use diagnostic settings in Azure Monitor to collect resource logs and to send platform metrics and the activity log to various destinations." "Create a separate diagnostic setting for each resource that you want to collect data from." Source: <https://learn.microsoft.com/azure/azure-monitor/essentials/diagnostic-settings>. Destinations include a Log Analytics workspace, a storage account, Event Hubs, and partner solutions. "A single diagnostic setting can define no more than one of each destination type." "Each resource can have up to five diagnostic settings." Same page. Resource logs are not collected until you create a setting.

```bicep
param location string = resourceGroup().location
// Placeholder values; the exercise uses its own SKUs, names, and categories.
param storageSkuName string
param workspaceSkuName string
param workspaceRetentionDays int
param metricCategory string

resource st 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'stmonkdemo917'
  location: location
  sku: {
    name: storageSkuName
  }
  kind: 'StorageV2'
}

resource law 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'lagblawmonkdemo'
  location: location
  properties: {
    sku: {
      name: workspaceSkuName
    }
    retentionInDays: workspaceRetentionDays
  }
}

resource diag 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'lagb-diag-monk'
  scope: st
  properties: {
    workspaceId: law.id
    metrics: [
      {
        category: metricCategory
        enabled: true
      }
    ]
  }
}
```

Which log/metric categories a resource exposes is resource-specific—read the resource's diagnostic blade or Learn reference when you reach the exercises. Storage **resource logs** hang off the blob, file, queue, and table **service child resources**, not the storage account itself, so pick the scope that exposes the category you need. When the destination is a Log Analytics workspace, `logAnalyticsDestinationType` chooses resource-specific tables versus the legacy `AzureDiagnostics` table: "Resource-specific: Data is written to individual tables for each category of the resource." Source: <https://learn.microsoft.com/azure/azure-monitor/essentials/resource-logs>.

Ad-hoc KQL over a neutral table (no exercise literals):

```kusto
AzureActivity
| where TimeGenerated > ago(1h)
| summarize count() by OperationNameValue
```

### Alerts, action groups, and processing rules

"Alerts help you detect and address issues before users notice them by proactively notifying you when Azure Monitor data indicates there might be a problem with your infrastructure or application." An alert rule combines resources, a signal, and conditions; "The alert initiates the associated action group and updates the state of the alert." Source: <https://learn.microsoft.com/azure/azure-monitor/alerts/alerts-overview>. **Action groups** are the notification and automation fan-out: "Action groups define who gets notified and what actions are taken when an alert fires." Source: <https://learn.microsoft.com/azure/azure-monitor/alerts/action-groups>. "You can add up to five action groups to a single alert rule." "Multiple alert rules can use the same action group." Same page. **Alert processing rules** are `Microsoft.AlertsManagement/actionRules`; they modify fired alerts (add or suppress action groups, filter, schedule) without rewriting every alert rule. Log search alerts use `Microsoft.Insights/scheduledQueryRules` and are **regional**, unlike metric alerts (`Microsoft.Insights/metricAlerts`), which use `location: 'global'`.

```bicep
// Placeholder values; scopes, schedules, severity, and thresholds come from the exercise.
param alertScopeResourceId string
param evaluationFrequency string
param windowSize string
param cpuThreshold int
param alertSeverity int

resource ag 'Microsoft.Insights/actionGroups@2023-01-01' = {
  name: 'lagb-ag-monknotify'
  location: 'Global'
  properties: {
    groupShortName: 'monknt'
    enabled: true
    emailReceivers: [
      {
        name: 'oncall-monk'
        emailAddress: 'oncall-monk@example.invalid'
        useCommonAlertSchema: true
      }
    ]
  }
}

resource alert 'Microsoft.Insights/metricAlerts@2018-03-01' = {
  name: 'lagb-alert-cpu-monk'
  location: 'global'
  properties: {
    severity: alertSeverity
    enabled: true
    scopes: [
      alertScopeResourceId
    ]
    evaluationFrequency: evaluationFrequency
    windowSize: windowSize
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allOf: [
        {
          name: 'HighCpuMonk'
          metricName: 'Percentage CPU'
          metricNamespace: 'Microsoft.Compute/virtualMachines'
          operator: 'GreaterThan'
          threshold: cpuThreshold
          timeAggregation: 'Average'
          criterionType: 'StaticThresholdCriterion'
        }
      ]
    }
    actions: [
      {
        actionGroupId: ag.id
      }
    ]
  }
}
```

A02 already used an action group on a budget; here the same resource type serves metric alerts. Pass frequency, window, severity, and threshold as parameters.

### Insights and Network Watcher

Azure Monitor **Insights** are curated portal experiences over the same data platform. For VMs, Learn's monitoring page: "Host metrics provide visibility into overall performance and load (CPU usage, network traffic, disk I/O). These are collected automatically at no cost." Guest metrics and guest logs need enhanced monitoring (Azure Monitor agent / data collection rules) and then incur ingestion. Source: <https://learn.microsoft.com/azure/azure-monitor/vm/monitor-vm>. Storage and network Insights follow the same pattern: portal-first interpretation, Bicep only where an Insights-related resource exists.

**Network Watcher**: "Azure Network Watcher provides a suite of tools to monitor, diagnose, view metrics, and enable or disable logs for Azure IaaS (Infrastructure-as-a-Service) resources." "Network Watcher isn't designed or intended for PaaS monitoring or Web analytics." Source: <https://learn.microsoft.com/azure/network-watcher/network-watcher-overview>. Tools include topology, Connection Monitor, IP flow verify, next hop, effective security rules, connection troubleshoot, and packet capture. **Connection Monitor**: "Connection monitor provides unified and continuous network connectivity monitoring." Source: <https://learn.microsoft.com/azure/network-watcher/connection-monitor-overview>. Use these on a lab VNet from A09–A11; do not invent capture output—quote only shipped fixtures if present.

## Worked example: Workspace left after the lab

You finish an A15 diagnostic lab, delete the storage account that sent metrics, and leave `lagblawmonkdemo` in the resource group because "an empty workspace should be free." Interactive retention still holds whatever Analytics Logs already landed; new diagnostic settings elsewhere in the subscription can keep writing to the same workspace id.

Learn: workspace create/maintain has no direct fee; you pay ingestion and retention (workspace overview). SPEC 10.7: first **5 GB/month** Analytics Logs free per billing account; beyond that **$2.30/GB** ingestion. Leaving a workspace that other resources still target is a subscription-wide ingestion risk, not a per-lab penny.

**The plausible wrong reading.** You might expect deleting the monitored resource to stop all Monitor charges automatically. Diagnostic settings and the workspace are separate resources; unused workspaces and leftover settings keep the path open until you remove them.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| Metrics vs logs | Metrics are time series. Logs are queryable records in a workspace (KQL). |
| Platform metrics vs guest metrics | Host/platform metrics arrive without an agent. Guest data needs AMA / enhanced monitoring and then bills ingestion. |
| Action group vs alert rule | The rule evaluates a signal. The action group notifies or automates when the rule fires. |
| Alert processing rule vs rewriting alerts | Processing rules add or remove (suppress) action groups on fired alerts. They don't stop the rule evaluating, and the alert is still recorded and listed. |
| Metric alert vs log search alert | Metric alerts are global (`metricAlerts`). Log search alerts are regional `scheduledQueryRules`. |
| Network Watcher vs Connection Monitor | Watcher is the regional toolbox. Connection Monitor is the continuous path-monitoring feature inside it. |
| Free 5 GB grant vs zero forever | The grant is per billing account per month for Analytics Logs. Past it, ingestion bills. |

## Official docs

These are reference, not the reading. The lesson is the reading; the links are where you go to confirm or go deeper.

- [Azure Monitor overview](https://learn.microsoft.com/azure/azure-monitor/overview)
- [Log Analytics workspace overview](https://learn.microsoft.com/azure/azure-monitor/logs/log-analytics-workspace-overview)
- [Diagnostic settings](https://learn.microsoft.com/azure/azure-monitor/essentials/diagnostic-settings)
- [Resource logs](https://learn.microsoft.com/azure/azure-monitor/essentials/resource-logs)
- [Alerts overview](https://learn.microsoft.com/azure/azure-monitor/alerts/alerts-overview)
- [Action groups](https://learn.microsoft.com/azure/azure-monitor/alerts/action-groups)
- [Manage alert rules](https://learn.microsoft.com/azure/azure-monitor/alerts/alerts-manage-alert-rules)
- [Monitor virtual machines](https://learn.microsoft.com/azure/azure-monitor/vm/monitor-vm)
- [Network Watcher overview](https://learn.microsoft.com/azure/network-watcher/network-watcher-overview)
- [Connection Monitor overview](https://learn.microsoft.com/azure/network-watcher/connection-monitor-overview)
- [Azure Monitor pricing](https://azure.microsoft.com/pricing/details/monitor/)

## Check yourself

1. **Does creating an empty Log Analytics workspace by itself incur an hourly platform fee?**
2. **Are resource logs collected for a storage account before any diagnostic setting exists?**
3. **Can one diagnostic setting send the same resource's logs to two different Log Analytics workspaces?**
4. **Does deleting a VM automatically delete a metric alert that scoped that VM?**
5. **Is Network Watcher intended as the primary tool for PaaS web analytics?**

<details>
<summary>Answers</summary>

1. No. Learn: no direct cost for creating or maintaining a workspace; you pay for ingestion and retention.
2. No. Learn: resource logs aren't collected by default—you create a diagnostic setting.
3. No. One setting allows at most one of each destination type; two workspaces need two settings.
4. No. Learn: "When you delete an Azure resource, associated metric alert rules aren't deleted automatically." Source: <https://learn.microsoft.com/azure/azure-monitor/alerts/alerts-manage-alert-rules>.
5. No. Learn: Network Watcher is not designed or intended for PaaS monitoring or Web analytics.

</details>

## Takeaways

- Metrics arrive for free as platform signals; Analytics Logs ingestion is free only inside the first 5 GB/month per billing account (SPEC 10.7), then $2.30/GB.
- Diagnostic settings are per resource and choose destinations; leftover settings and workspaces are a subscription-wide cost risk.
- Alert rules evaluate; action groups notify; processing rules reshape fired alerts without stopping evaluation.
- Insights are portal lenses over the same data; guest VM depth needs the agent path.
- Network Watcher diagnoses IaaS paths; Connection Monitor watches them continuously—tear lab monitors and workspaces down when finished.

## Exercises

Exercises in this unit:

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-diagnostic-settings-and-workspace | WRITE | S | Diagnostic settings + Log Analytics workspace |
| 2 | e02-metric-alert-and-action-group | WRITE | S | Metric alert rule + action group |
| 3 | e03-log-search-alert-rule | MODIFY | S | Log search alert rule |
| 4 | e04-broken-alert-scope | BUG | S | Alert scoped to the wrong resource |
| 5 | e05-predict-alert-processing | PREDICT | S | What does this processing rule change? |
| 6 | e06-network-watcher-and-insights | PORTAL, CLI | S | Network Watcher / Connection Monitor + Insights |

## Drills

| # | Folder | Skill |
|---|--------|-------|
| 1 | r01-diagnostic-setting-categories | Set diagnostic setting categories to a workspace |
| 2 | r02-action-group-receiver | Add a receiver to an action group |
