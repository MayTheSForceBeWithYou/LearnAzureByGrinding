# Notes

**Why it is correct.** `Assert-LabContext -Scope Resource` first. Then `az storage share-rm snapshot --name --storage-account --resource-group` and `az storage share-rm list --storage-account --resource-group --include-snapshot`. ARM (`share-rm`) works with shared-key access off.

**Numbers / SKUs.** `az storage share-rm snapshot` is Preview. Flags from <https://learn.microsoft.com/cli/azure/storage/share-rm#az-storage-share-rm-snapshot> and `--include-snapshot` on <https://learn.microsoft.com/cli/azure/storage/share-rm#az-storage-share-rm-list>

**Alternatives.** Data-plane `az storage share snapshot` needs an account key; this drill grades the ARM command.

**The usual mistake.** Using `az storage share snapshot` (key-based) or listing without `--include-snapshot`.
