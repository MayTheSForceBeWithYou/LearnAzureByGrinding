# a17-e03-predict-exam-scenarios

Fixtures are constructed (all-zero IDs). See `fixtures/NOTE.md`. Not official exam items.

## Scenario 1 Pat
denied. `lagb-pat@lab.example` holds Reader at resource group `lagb-a17-lab` only. Reader is "View all resources, but does not allow you to make any changes" (`*/read`, id `acdd72a7-3385-48ef-bd42-f606fba81ae7`). Creating a storage account is a write. Source: <https://learn.microsoft.com/azure/role-based-access-control/built-in-roles>.

## Scenario 1 Sam
allowed. `lagb-sam@lab.example` holds Contributor at the subscription. Contributor "Grants full access to manage all resources" but cannot assign roles (id `b24988ac-6180-42a0-ab88-20f7382dd24c`). Resource group `lagb-a17-lab` inherits that subscription assignment. Source: <https://learn.microsoft.com/azure/role-based-access-control/built-in-roles> and <https://learn.microsoft.com/azure/role-based-access-control/scope-overview> ("Lower levels inherit role permissions from higher levels.").

## Scenario 2 Storage firewall
denied. `lagbstora17e03` `networkRuleSet.defaultAction` is `Deny`. The only `ipRules` value is `203.0.113.10`. Client `198.51.100.24` is not in that list, so the public endpoint denies the call. A SAS does not grant access beyond the configured network rules. Source: <https://learn.microsoft.com/azure/storage/common/storage-network-security>.

## Scenario 3 NSG inbound 443 from Internet
Deny, `DenyAllInBound`. Subnet NSG `nsg-a17e03-app` is processed first. Custom `Allow-443-VNet` (priority 200) matches source `VirtualNetwork`, not Internet. Default `DenyAllInBound` (priority 65500) then denies. There is no NIC NSG. Source: <https://learn.microsoft.com/azure/virtual-network/network-security-group-how-it-works> and <https://learn.microsoft.com/azure/virtual-network/network-security-groups-overview> (Default security rules).

## Scenario 4 Deallocated VM
not billed for compute. `vm-a17e03-web` is `PowerState/deallocated`. Instance usage is not billed. Disks and networking can still incur charges. Source: <https://learn.microsoft.com/azure/virtual-machines/states-billing> (Power states and billing).

## Scenario 4 Stopped VM
billed. `vm-a17e03-app` is `PowerState/stopped` (allocated / PoweredOff). Compute is billed. Disks and networking also bill. Source: <https://learn.microsoft.com/azure/virtual-machines/states-billing>.

## Scenario 5 Vault type
Recovery Services vault `rsv-a17e03` (`Microsoft.RecoveryServices/vaults`). Azure VM backup is orchestrated in a Recovery Services vault. Backup vault `abv-a17e03` (`Microsoft.DataProtection/backupVaults`) is for newer workloads such as Azure Blob and Azure Database for PostgreSQL, not Azure VM backup. Sources: <https://learn.microsoft.com/azure/backup/backup-support-matrix> and <https://learn.microsoft.com/azure/backup/backup-vault-overview>.
