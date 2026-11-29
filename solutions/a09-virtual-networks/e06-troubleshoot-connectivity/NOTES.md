# Notes

**Why it is correct.** `Assert-LabContext -Scope Resource` first, then `az network nic show-effective-route-table -g -n` and `az network watcher show-next-hop --dest-ip --source-ip --vm -g`. No login, no `az account set`.

**Numbers / SKUs.** Tests mock a NIC `nic-app` in `lagb-a09-e06`. Live commands need a running VM; use the A10 e03 lab with `deployTestVm=true`.

**Alternatives.** `--nic` is optional on `show-next-hop` when the VM has one NIC. `--ids` can replace `-g`/`-n` on the effective-route command.

**The usual mistake.** Calling `az` before `Assert-LabContext`, or hard-coding the resource group instead of `$ResourceGroup`.
