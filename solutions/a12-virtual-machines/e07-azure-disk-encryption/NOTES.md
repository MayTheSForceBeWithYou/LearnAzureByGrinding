# Notes

**Why it is correct.** ADE encrypts OS and data disks inside the guest (DM-Crypt on Linux) with keys in a same-region Key Vault that has enabled-for-disk-encryption (the ADE platform grant; it still applies on an RBAC vault). SSE is always-on storage-cluster encryption (no temp/cache). Encryption at host covers temp, cache, and the compute-to-storage path without using VM CPU. ADE retires 15 September 2028; the AZ-104 guide as of 17 April 2026 names encryption at host as the official bullet, and SPEC 0.3.5 keeps both. `main.bicep` is unchanged.

**Numbers / SKUs.** Linux ADE: 2 GB RAM data-only, 8 GB OS+data. `Standard_B1s` (1 GiB) is below both. Optional lab VM is `Standard_B2s_v2` (8 GiB) with `VolumeType: All`. Sources: <https://learn.microsoft.com/azure/virtual-machines/linux/disk-encryption-overview>, <https://learn.microsoft.com/azure/virtual-machines/disk-encryption-overview>, <https://learn.microsoft.com/azure/virtual-machines/sizes/general-purpose/bsv2-series>.

**Alternatives.** Skip the live lab; the EXPLAIN headings are the graded artefact. Encryption at host is the post-ADE path (`securityProfile.encryptionAtHost`; mutually exclusive with ADE).

**The usual mistake.** Treating SSE as "the disk is encrypted in the guest," or deploying ADE on `Standard_B1s`. Live `up.bicep` still points Key Vault AuditEvent diagnostics at a labelled all-zero example workspace id (A06 e04 pattern) so Security L1 `Azure.KeyVault.Logs` expands offline; a real workspace id must be passed for a live diagnostic setting to succeed.
