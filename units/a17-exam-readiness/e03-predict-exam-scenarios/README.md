# a17-e03-predict-exam-scenarios `[PREDICT]` (S)

## Goal

Read `fixtures/scenarios.json`. Predict the outcome of each exam-style scenario below. Write `ANSWER.md`. Do not change the fixture or `main.bicep`. Do not call Azure.

The fixture is constructed (all-zero IDs; see `fixtures/NOTE.md`). It is not a live capture and not an official exam item.

## Scenarios

Each scenario uses only the objects in the fixture. No other roles, NSGs, IP rules, or vaults exist.

1. **RBAC.** `lagb-pat@lab.example` holds **Reader** at resource group `lagb-a17-lab`. `lagb-sam@lab.example` holds **Contributor** at the subscription. Action: create storage account `lagbstora17e03b` in `lagb-a17-lab`. Under **Scenario 1 Pat** / **Scenario 1 Sam**, write `allowed` or `denied` and name the role and scope. Reader is view-only (`*/read`). Contributor can manage resources but cannot assign roles. Lower scopes inherit assignments from higher scopes. Sources: <https://learn.microsoft.com/azure/role-based-access-control/built-in-roles> (Reader id `acdd72a7-3385-48ef-bd42-f606fba81ae7`; Contributor id `b24988ac-6180-42a0-ab88-20f7382dd24c`) and <https://learn.microsoft.com/azure/role-based-access-control/scope-overview> (Scope levels: "Lower levels inherit role permissions from higher levels.").
2. **Storage firewall.** Account `lagbstora17e03` has `networkRuleSet.defaultAction` `Deny` and one IP rule `203.0.113.10`. A client at `198.51.100.24` calls the public blob endpoint, authorized as a data-plane identity. Under **Scenario 2 Storage firewall**, write `allowed` or `denied` and which rule decides it. When network rules are configured, only allowed sources reach the public endpoint; other traffic is denied. SAS does not punch a hole through those rules. Source: <https://learn.microsoft.com/azure/storage/common/storage-network-security> (opening paragraphs; "SAS tokens that grant access to a specific IP address limit the token holder's access, but they don't grant new access beyond configured network rules.").
3. **NSG.** Subnet NSG `nsg-a17e03-app` has custom inbound TCP 443 from `VirtualNetwork` at priority 200, plus the default inbound rules. There is **no NIC NSG**. Flow: inbound TCP 443 from the Internet to a NIC in that subnet. Under **Scenario 3 NSG inbound 443 from Internet**, write Allow or Deny and the deciding rule name. Inbound: subnet NSG first, then NIC NSG. Default `DenyAllInBound` is priority 65500. Source: <https://learn.microsoft.com/azure/virtual-network/network-security-group-how-it-works> and <https://learn.microsoft.com/azure/virtual-network/network-security-groups-overview> (Default security rules).
4. **VM billing.** `vm-a17e03-web` is `PowerState/deallocated`. `vm-a17e03-app` is `PowerState/stopped` (allocated). Under each heading, say whether **compute (instance) usage** is billed (`billed` / `not billed`) and what still bills. Disks and networking can still bill when compute does not. Source: <https://learn.microsoft.com/azure/virtual-machines/states-billing> (Power states and billing).
5. **Backup vault type.** You must back up an **Azure virtual machine** in this subscription. The fixture has Recovery Services vault `rsv-a17e03` (`Microsoft.RecoveryServices/vaults`) and Backup vault `abv-a17e03` (`Microsoft.DataProtection/backupVaults`). Under **Scenario 5 Vault type**, name which vault type you use and why. Azure VM backup uses a Recovery Services vault. Backup vaults hold newer workloads (Blob, PostgreSQL, and others named on that page), not Azure VM backup. Sources: <https://learn.microsoft.com/azure/backup/backup-support-matrix> (Vault support / Azure VM backup) and <https://learn.microsoft.com/azure/backup/backup-vault-overview>.

## Constraints

- `ANSWER.md` uses the required headings exactly, with text under each.
- Do not invent extra CLI output. Do not change the fixture or `main.bicep`.
- No new billable resources. There is no `up.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## Scenario 1 Pat`
- `## Scenario 1 Sam`
- `## Scenario 2 Storage firewall`
- `## Scenario 3 NSG inbound 443 from Internet`
- `## Scenario 4 Deallocated VM`
- `## Scenario 4 Stopped VM`
- `## Scenario 5 Vault type`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.
