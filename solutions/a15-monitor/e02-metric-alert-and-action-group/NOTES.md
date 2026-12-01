# Notes

**Why it is correct.** Action group is global with a 12-character short name and an `example.com` email. The metric alert is global, scoped to the storage account, `Transactions` Total GreaterThan 10, check every PT5M, lookback PT15M, severity 3.

**Numbers / SKUs.** Storage `lagba15e02*` Standard_LRS StorageV2. Action group `ag-a15e02-email` / `a15e02ag` / `a15-alerts@example.com`. Alert `alert-a15e02-tx`.

**Alternatives.** A log-search alert on the same storage would need a workspace (e03). Dynamic thresholds are not this exercise.

**The usual mistake.** Window smaller than frequency, or putting the action group in a regional location instead of `global`.
