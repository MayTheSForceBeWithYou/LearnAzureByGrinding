# a15-e05-predict-alert-processing

Fixtures are constructed (all-zero subscription IDs). See `fixtures/NOTE.md`. Alert processing rules change which action groups run; they do not stop the alert from firing. Suppression (`RemoveAllActionGroups`) has higher priority than apply (`AddActionGroups`). A rule applies only when the fired alert's target is inside the rule's `scopes` and every filter matches. Source: <https://learn.microsoft.com/azure/azure-monitor/alerts/alerts-processing-rules>.

## Saturday storage metric alert
None. `alert-a15e05-tx` is Sev2 on storage `lagba15e05logs`. `apr-a15e05-weekend` matches (storage scope, Saturday UTC) and removes every action group, including `ag-a15e05-ops`. `apr-a15e05-sev1` does not match (severity is Sev2, not Sev0/Sev1).

## Saturday workspace log alert
`ag-a15e05-ops` and `ag-a15e05-oncall`. `alert-a15e05-blob` is Sev1 on workspace `lagb-a15e05-logs`. Weekend suppression does not apply (workspace is outside the storage scope). The rule's own action group is ops. `apr-a15e05-sev1` matches (resource-group scope, Sev1) and adds on-call.

## Tuesday storage metric alert
`ag-a15e05-ops`. Tuesday is outside the weekend schedule. Sev2 is outside the Sev0/Sev1 add-on-call filter. The metric alert's own action group (ops) runs.

## Tuesday workspace log alert
`ag-a15e05-ops` and `ag-a15e05-oncall`. Weekend suppression does not apply. Sev1 plus resource-group scope matches `apr-a15e05-sev1`, so on-call is added to ops.

## Suppression versus add action groups
If both kinds of processing rule match the same fired alert, suppression wins and **no** action group runs. That pair does not occur in these four events: the weekend suppress is storage-only, and the Sev1 add is severity-filtered, so they never both match here.
