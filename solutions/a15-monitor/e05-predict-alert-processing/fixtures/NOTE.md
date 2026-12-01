This folder is **constructed**, not a live capture.

- Subscription, resource-group, and resource IDs use the all-zero GUID `00000000-0000-0000-0000-000000000000`.
- `action-rules.json` imitates `az monitor alert-processing-rule list` for `apr-a15e05-weekend` and `apr-a15e05-sev1` in `main.bicep`. Command reference: <https://learn.microsoft.com/cli/azure/monitor/alert-processing-rule#az-monitor-alert-processing-rule-list>.
- `fired-alerts.json` is a constructed list of four Fired alerts (not a live `az` payload) that match the table in the README.
- No `az` command was run against Azure to produce these files. Live alerts are not required to answer.
