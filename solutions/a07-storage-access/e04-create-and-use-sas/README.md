# a07-e04-create-and-use-sas `[CLI]` `[LAB]` (S)

## Goal

Fill in `Invoke-CreateAndUseBlobSas` so it mints an **account-key service SAS** for one blob and downloads that blob with the token. Tests mock `az`. Optionally deploy the lab account (the only account in this batch with shared-key access on) and run the same commands live.

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- Call `Assert-LabContext -Scope Resource -LabEnv $LabEnv` **before** any `az` call. Never `az login`, `Connect-AzAccount`, `Connect-MgGraph`, or `az account set`.
- Mint the token with `az storage blob generate-sas` using `--account-name`, `--container-name`, `--name`, `--account-key`, and `--expiry` from the function parameters. Command reference: <https://learn.microsoft.com/cli/azure/storage/blob#az-storage-blob-generate-sas>.
- Do **not** pass `--as-user`. `--as-user` (with `--auth-mode login`) requests a **user-delegation SAS**, signed with a user-delegation key from Microsoft Entra ID. This exercise grades an account-key **service SAS**. Contrast: the same `generate-sas` page documents `--as-user` / `--auth-mode`. Overview of SAS types: <https://learn.microsoft.com/azure/storage/common/storage-sas-overview>.
- Download with `az storage blob download --sas-token` (pass the token the previous command printed). Command reference: <https://learn.microsoft.com/cli/azure/storage/blob#az-storage-blob-download> (`--sas-token`).
- Tests mock `az` and `Assert-LabContext`. Live `az` is optional, student-run, never CI. Live practice uses this exercise's lab.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

## Lab

Optional. **While this lab is up:** the account **accepts account keys and SAS** (`allowSharedKeyAccess: true` — the only file in this batch that sets that). Its firewall **admits only your public IPv4** (`networkAcls.defaultAction` Deny plus one `ipRules` entry). lab-up tags `expires` for **8 hours** (default `New-LabTags`). Tear it down the same day.

`up.ps1` takes your IPv4 from `LAGB_CLIENT_IP`, optional `clientIp` on `.lab-env.json`, or a lookup of `https://api.ipify.org`, and overlays it on `allowedIp` together with lab-up's tags and location.

**Cost class:** empty StorageV2 Hot LRS in East US is effectively **$0** for a few KB and a 1–2 hour lab. Capacity is billed per GB-month.

Retail Prices API query, run **28 November 2026** (UTC):

```
https://prices.azure.com/api/retail/prices?$filter=productName eq 'Blob Storage' and meterName eq 'Hot LRS Data Stored' and armRegionName eq 'eastus'
```

Result used: **Blob Storage**, sku **Hot LRS**, meter **Hot LRS Data Stored**, **$0.0208 / GB / Month**, currency USD, `armRegionName` eastus, `type` Consumption, `tierMinimumUnits` 0 (the first paid GB at the 0-tier). Official page: <https://azure.microsoft.com/pricing/details/storage/blobs/>.

**Nothing in this lab is assigned at subscription scope.** While it is up, only the course-tagged resource group is affected. Creating resources in other groups or regions is not denied by this lab. The storage firewall does not change any other account.

**Teardown:** `pwsh -File ../../../scripts/lab/lab-down.ps1 -Path .`. `down.ps1` requests `az group delete --yes --no-wait` (it does not wait for the group to vanish). Confirm with `az group exists --name <rg>`. Soft-deleted storage can linger; `lab-sweep` still lists leftovers.

Live deploy is `pwsh -File ../../../scripts/lab/lab-up.ps1 -Path .` after `.lab-env.json` exists and the A02 budget is in place. `up.ps1` follows the C1 contract: LabGuard already refused a Deloitte/work tenant; it never runs `az login` or `az account set`; it honours `-WhatIf`; it throws on failure. A02's budget must already be in place.

<details>
<summary>Hint</summary>

`Assert-LabContext -Scope Resource -LabEnv $LabEnv` first. `$token = az storage blob generate-sas --account-name $AccountName --container-name $ContainerName --name $BlobName --account-key $AccountKey --expiry $Expiry --https-only --permissions r --output tsv`. Then `az storage blob download --account-name $AccountName --container-name $ContainerName --name $BlobName --file $Destination --sas-token $token`.

</details>
