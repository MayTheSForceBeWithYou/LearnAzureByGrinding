# Notes

**Why it is correct.** Weekend `RemoveAllActionGroups` is scoped to the storage account, so it cannot strip the workspace log alert. Sev1 add-on-call is always-on at resource-group scope, so it attaches `ag-a15e05-oncall` only to Sev0/Sev1. Suppression would win if both matched; they do not in this fixture.

**Numbers / SKUs.** Storage `lagba15e05logs`. Workspace `lagb-a15e05-logs` PerGB2018 30-day. Action groups `ag-a15e05-ops` / `ag-a15e05-oncall`. Metric alert Sev2 PT5M/PT15M. Log alert Sev1 `StorageBlobLogs`. Processing rules `apr-a15e05-weekend` (Saturday/Sunday UTC) and `apr-a15e05-sev1`.

**Alternatives.** Alert processing rules do not stop an alert from evaluating or firing; to stop evaluation you disable the alert rule itself. This exercise grades the two processing-rule actions in the 2021-08-08 `actionRules` API: `AddActionGroups` and `RemoveAllActionGroups`.

**The usual mistake.** Applying the weekend suppress to the workspace because both resources sit in the same resource group — `scopes` on that rule is the storage account, not the RG.
