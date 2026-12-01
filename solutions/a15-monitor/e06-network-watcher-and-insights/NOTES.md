# Notes

**Why it is correct.** Headings match metrics explorer, the three Insights blades the AZ-104 outline names, Network Watcher auto-enable, Connection Monitor as optional, ad-hoc KQL on `StorageBlobLogs`, and the three CLI command shapes. `main.bicep` is unchanged. No new billable resources on the default path.

**Numbers / SKUs.** Reference names only: `lagb-vnet`, `lagb-vnet-hub` / `lagb-vnet-spoke`, `lagb-vnet-app`, `lagb-vnet-bastion`, `vm-a12e01-linux`, `lagb-c2-hub` / `lagb-c2-spoke1` / `lagb-c2-spoke2`. Connection Monitor free grant 10 tests/month.

**Alternatives.** Connection troubleshoot is a point-in-time diagnostic check, not continuous Connection Monitor. Guest VM Insights is a later, optional enablement.

**The usual mistake.** Deploying a new VNet or VM "so Network Watcher has something to watch," or leaving a Connection Monitor running past the 10-test grant.
