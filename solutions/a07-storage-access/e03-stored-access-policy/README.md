# a07-e03-stored-access-policy `[CLI]` (S)

## Goal

Fill in `Invoke-StoredAccessPolicySas` so it creates a stored access policy on a blob container, then mints a service SAS bound to that policy. Tests mock `az`. To run the same commands live, use the e04 lab (that account is the one in this unit that accepts account keys).

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- Call `Assert-LabContext -Scope Resource -LabEnv $LabEnv` **before** any `az` call. Never `az login`, `Connect-AzAccount`, `Connect-MgGraph`, or `az account set`.
- Create the policy with `az storage container policy create` (`--account-name`, `--container-name`, `--name`, `--permissions`, `--expiry`, and `--account-key` from the function parameters). Command reference: <https://learn.microsoft.com/cli/azure/storage/container/policy#az-storage-container-policy-create>.
- Then mint the SAS with `az storage container generate-sas --policy-name` (the blob variant `az storage blob generate-sas --policy-name` is also accepted by Learn; this exercise grades the container command). Command reference: <https://learn.microsoft.com/cli/azure/storage/container#az-storage-container-generate-sas> (`--policy-name`).
- Do not pass `--as-user`. A stored access policy applies only to a **service SAS**. A service SAS is signed with the **account key**. A user-delegation SAS is signed with a user-delegation key from Microsoft Entra ID and **cannot** carry a stored access policy (`si`). Source: <https://learn.microsoft.com/azure/storage/common/storage-sas-overview> (sections **Types of shared access signatures** and **Stored access policies**).
- A new or changed stored access policy can take up to 30 seconds to take effect, and requests with a SAS bound to it may return 403 during that window. A container can hold at most five stored access policies. Source: <https://learn.microsoft.com/rest/api/storageservices/define-stored-access-policy>.
- That is why this script takes an account key: the CLI signs a service SAS with the key. Course accounts keep `allowSharedKeyAccess: false` except the e04 lab `up.bicep`. Point live practice at that lab.
- Tests mock `az` and `Assert-LabContext`. Live `az` is optional, student-run, never CI.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

`Assert-LabContext -Scope Resource -LabEnv $LabEnv` first. Then `az storage container policy create --account-name $AccountName --container-name $ContainerName --name $PolicyName --permissions $Permissions --expiry $Expiry --account-key $AccountKey`, then `az storage container generate-sas --account-name $AccountName --container-name $ContainerName --policy-name $PolicyName --account-key $AccountKey`.

</details>
