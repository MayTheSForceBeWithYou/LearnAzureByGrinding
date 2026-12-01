# Notes

**Why it is correct.** `scopes` is the storage account. The workspace stays in the template because the starter shipped it; the defect was only the alert target.

**Numbers / SKUs.** Workspace `lagb-a15e04-logs`. Storage `lagba15e04*` Standard_LRS. Alert `alert-a15e04-tx` PT5M / PT15M, Transactions Total GreaterThan 10, severity 3.

**Alternatives.** A log-search alert (e03) is scoped to a workspace on purpose. This exercise is a metric alert.

**The usual mistake.** Deleting the workspace, or changing frequency/window instead of `scopes`.
