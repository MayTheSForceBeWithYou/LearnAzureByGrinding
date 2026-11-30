# Notes

**Why it is correct.** `Assert-LabContext -Scope Resource` first, then `az network lb show -g -n`, `az network lb probe list -g --lb-name`, and `az network lb rule list -g --lb-name`. Lab files (`up.bicep`, `up.bicepparam`, `up.ps1`, `down.ps1`) are byte-identical to the starter; the student entry is `main.ps1`. ANSWER.md uses the constructed fixtures, not invented CLI output.

**Numbers / SKUs.** Standard public LB `lbe-a11e06-app`, pool `bepool-app`. Constructed probe Http **8080** `/healthz`; constructed rule TCP **80 → 80**. Lab default probe is port 80 (aligned with the rule); the fixture mismatch is the teaching defect. Optional backends: two Linux `Standard_B1s`, no public IP, SSH-key auth only.

**Alternatives.** Portal blades (Health probes, Load balancing rules, Backend health) show the same facts. `az network lb probe show` / `rule show` are one-object variants.

**The usual mistake.** Calling `az` before `Assert-LabContext`, or writing live probe/rule output into `ANSWER.md` instead of the constructed fixture. **Default outbound access:** lab VMs have no public IP and the LB has no outbound rule, so they would use default outbound access unless a NAT gateway or outbound rule is added. Source: <https://learn.microsoft.com/azure/virtual-network/ip-services/default-outbound-access>.
