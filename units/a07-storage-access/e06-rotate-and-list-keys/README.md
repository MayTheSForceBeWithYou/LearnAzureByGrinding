# a07-e06-rotate-and-list-keys `[CLI]` (S)

## Goal

Fill in `Invoke-RotateStorageAccountKeys` so it lists both account keys, then rotates them in Learn's documented order. Write `ANSWER.md` with the four rotation steps. Tests mock `az`. To run live, use the e04 lab (that account is the one in this unit that accepts account keys).

> **This starter is supposed to fail its tests, on purpose.** A Bicep or ARM starter is valid and it compiles. A CLI/PowerShell drill starter is valid PowerShell and it parses. The resources, property changes, or commands you must write are not there yet, so the tests fail. There are no placeholder resources, and nothing to uncomment or delete to make the tests pass.

## Constraints

- Call `Assert-LabContext -Scope Resource -LabEnv $LabEnv` **before** any `az` call. Never `az login`, `Connect-AzAccount`, `Connect-MgGraph`, or `az account set`.
- List keys with `az storage account keys list --account-name` and `--resource-group`. Command reference: <https://learn.microsoft.com/cli/azure/storage/account/keys#az-storage-account-keys-list>.
- Rotate with `az storage account keys renew --key primary` then `--key secondary` (`primary` and `secondary` are the allowed values). Command reference: <https://learn.microsoft.com/cli/azure/storage/account/keys#az-storage-account-keys-renew>.
- Follow **Manually rotate access keys** exactly: switch application connection strings to the **secondary** key, regenerate the **primary**, switch applications to the **new primary**, regenerate the **secondary**. Source: <https://learn.microsoft.com/azure/storage/common/storage-account-keys-manage> (section **Manually rotate access keys**). Regenerating the key currently in use would drop clients that still hold the old value.
- The CLI commands are the two `keys renew` calls. Switching clients is configuration outside `az`; record it under the ANSWER headings.
- Tests mock `az` and `Assert-LabContext`. Live `az` is optional, student-run, never CI. Course accounts keep `allowSharedKeyAccess: false` except the e04 lab.

Required `ANSWER.md` headings (exact lines):

- `## Switch clients to the secondary`
- `## Regenerate the primary`
- `## Switch clients to the new primary`
- `## Regenerate the secondary`

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work. `verify-all.ps1` is the author tool; an untouched starter is supposed to fail it.

<details>
<summary>Hint</summary>

`Assert-LabContext -Scope Resource -LabEnv $LabEnv` first. Then `az storage account keys list --account-name $AccountName --resource-group $ResourceGroup`, `az storage account keys renew --account-name $AccountName --resource-group $ResourceGroup --key primary`, then the same `keys renew` with `--key secondary`.

</details>
