# Notes

**Why it is correct.** `Assert-LabContext -Scope Resource` first, then `az network nic list-effective-nsg -g -n` and `az network watcher test-ip-flow --direction --local --protocol --remote --vm -g`. Lab files (`up.bicep`, `up.bicepparam`, `up.ps1`, `down.ps1`) are byte-identical to the starter; the student entry is `main.ps1`.

**Numbers / SKUs.** Tests mock NIC `nic-web`, local `10.40.1.4:443`, remote `10.40.1.20:50000`, Inbound TCP. Lab default Bastion **Basic**; Standard is opt-in. Optional B1s VM is `deployTestVm=true` with SSH-key auth only.

**Alternatives.** `--nic` is optional on `test-ip-flow` when the VM has one NIC. Portal NIC blade "Effective security rules" and Network Watcher IP flow verify show the same facts.

**The usual mistake.** Calling `az` before `Assert-LabContext`, or inventing CLI output in `ANSWER.md` instead of using the constructed fixture.
