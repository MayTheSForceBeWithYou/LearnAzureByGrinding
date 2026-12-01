# a15-e05-predict-alert-processing `[PREDICT]` (S)

## Goal

Read `main.bicep` and the **constructed** fixtures. Predict which **action groups run** (notifications) for four Fired alerts, given two alert processing rules. Do not change `main.bicep`. Do not call Azure.

Alert processing rules modify fired alerts; they do not stop the alert condition from evaluating. **Suppression** (`RemoveAllActionGroups`) strips every action group from the fired alert. **Apply action groups** (`AddActionGroups`) adds groups. Suppression has **higher priority**: if both kinds match the same fired alert, no action group runs. Source: <https://learn.microsoft.com/azure/azure-monitor/alerts/alerts-processing-rules> (What should this rule do?; "The suppression action has a higher priority over the Apply action groups action"). The Azure resource type is still `Microsoft.AlertsManagement/actionRules`. Source: same page ("previously known as action rules") and <https://learn.microsoft.com/azure/templates/microsoft.alertsmanagement/actionrules> (`2021-08-08`).

A rule applies only to alerts fired on resources **inside its `scopes`**. Filters are AND across fields, OR across values of one field. Source: same processing-rules page (Scope and filters).

## Topology in `main.bicep`

| Resource | Role |
|---|---|
| Storage `lagba15e05logs` | Metric alert target |
| Workspace `lagb-a15e05-logs` | Log search alert target |
| Action group `ag-a15e05-ops` | Email `ops@example.com`. Attached to both alert rules |
| Action group `ag-a15e05-oncall` | Email `oncall@example.com`. Not on either alert rule |
| Metric alert `alert-a15e05-tx` | Severity **2**, `Transactions` on the storage account, actions: ops |
| Log search alert `alert-a15e05-blob` | Severity **1**, `StorageBlobLogs \| where Category == "StorageRead"`, scopes: workspace, actions: ops |
| Processing rule `apr-a15e05-weekend` | `RemoveAllActionGroups`. Scope: **storage account**. Weekly Saturday and Sunday, timezone **UTC**, whole day (no start/end time) |
| Processing rule `apr-a15e05-sev1` | `AddActionGroups` `ag-a15e05-oncall`. Scope: **resource group**. Condition Severity Equals `Sev0` or `Sev1`. Always on (no schedule) |

## Fixtures

`fixtures/action-rules.json` imitates `az monitor alert-processing-rule list`. `fixtures/fired-alerts.json` is a constructed Fired list (not live `az` output). Subscription IDs are all-zero (see `fixtures/NOTE.md`). Command reference: <https://learn.microsoft.com/cli/azure/monitor/alert-processing-rule#az-monitor-alert-processing-rule-list>.

Four Fired events, all `monitorCondition: Fired`:

| When (UTC) | Alert | Target | Severity |
|---|---|---|---|
| Saturday 2026-12-05 02:00 | `alert-a15e05-tx` | storage | Sev2 |
| Saturday 2026-12-05 02:05 | `alert-a15e05-blob` | workspace | Sev1 |
| Tuesday 2026-12-08 14:00 | `alert-a15e05-tx` | storage | Sev2 |
| Tuesday 2026-12-08 14:05 | `alert-a15e05-blob` | workspace | Sev1 |

Under each heading, name which action groups **send a notification** (`ag-a15e05-ops`, `ag-a15e05-oncall`, both, or none). The alert still appears in the fired list either way.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Do not invent extra CLI output. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## Saturday storage metric alert`
- `## Saturday workspace log alert`
- `## Tuesday storage metric alert`
- `## Tuesday workspace log alert`
- `## Suppression versus add action groups`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
