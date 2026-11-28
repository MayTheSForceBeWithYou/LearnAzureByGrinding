# Notes

**Why it is correct.** `Assert-LabContext -Scope Resource` first. `$env:AZCOPY_AUTO_LOGIN_TYPE = 'AZCLI'`, then `azcopy copy --recursive`. No SAS `sig=`, no account key on the URLs. Storage Explorer ANSWER headings describe Entra sign-in, not keys.

**Numbers / SKUs.** Storage Blob Data Contributor `ba92f5b4-2d11-453d-a403-e96b0029c9fe`: <https://learn.microsoft.com/azure/role-based-access-control/built-in-roles/storage#storage-blob-data-contributor>. AzCopy Entra auto-login: <https://learn.microsoft.com/azure/storage/common/storage-use-azcopy-authorize-azure-active-directory>

**Alternatives.** Interactive `azcopy login` is the other documented Entra path; tests are non-interactive so they grade `AZCOPY_AUTO_LOGIN_TYPE=AZCLI`.

**The usual mistake.** Putting a SAS on the URL, or skipping the environment variable so AzCopy tries anonymous / key auth.
