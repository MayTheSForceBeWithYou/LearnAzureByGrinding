# A07: Storage access, SAS, keys, and IP firewalls

## Advance organizer

You have created storage accounts with chosen SKUs, redundancy levels, and encryption settings. This unit teaches Azure Storage access control: restricting access with IP firewall rules, understanding shared access signatures (SAS) and stored access policies, managing access keys and rotation, and comparing account-key-based SAS with user delegation SAS. After this unit you can configure IP-based network restrictions for a storage account, explain what a SAS token authorizes, describe the relationship between stored access policies and service SAS, explain why key rotation avoids outages, and distinguish user delegation SAS from account-key SAS.

You must already know: **A00** (Bicep language), **A01** (deployments and ARM), **A03** (resource organization), **A04** (Policy and RBAC), and **A06** (storage accounts).

After this unit you can:
- Configure IP firewall rules on a storage account to allow or deny traffic by source address
- Explain what account SAS, service SAS, and user delegation SAS authorize
- Describe how stored access policies apply to service SAS and enable revocation
- Explain why key rotation (secondary first, then primary) avoids service interruption
- Decode SAS query parameters (sp, se, sr, sip, spr, si) and determine what a token permits
- Compare account-key-based SAS with user delegation SAS (Entra-signed, keyless, Blob only)

## Foundations

### Storage account network access

By default, a storage account accepts requests from any network. You restrict access with **network rules** configured in the account's `networkAcls` property. Network rules include **IP firewall rules** (allow or deny based on source IP address or CIDR range) and **virtual network rules** (allow traffic from specific VNets and subnets, taught in A10). This unit teaches IP firewall rules only.

An IP firewall rule specifies an allowed IP address or CIDR range. When you set the account's default action to `Deny`, only requests from allowed IP addresses or trusted Azure services reach the storage account. When the default action is `Allow`, the IP rules have no effect (the account is open to all networks). See <https://learn.microsoft.com/azure/storage/common/storage-network-security>.

The `networkAcls` property has three fields relevant to IP firewalls:

- **defaultAction**: `Allow` or `Deny`. When `Deny`, only traffic matching an IP rule, a virtual network rule, or the bypass setting is permitted.
- **ipRules**: an array of objects, each with a `value` (an IPv4 address or CIDR range, such as `203.0.113.5` or `203.0.113.0/24`) and an `action` (`Allow`). Azure supports only Allow rules; deny-by-IP is not supported (you deny by setting `defaultAction: 'Deny'` and listing only the allowed IPs).
- **bypass**: a string listing trusted Microsoft services that can bypass the firewall even when `defaultAction` is `Deny`. Common values are `AzureServices` (all trusted Azure services), `Logging`, `Metrics`, or `None`. Multiple services are comma-separated (for example, `'AzureServices,Logging'`). See <https://learn.microsoft.com/azure/storage/common/storage-network-security#trusted-microsoft-services>.

You configure these in Bicep under `properties.networkAcls`. After deployment, you confirm the rules with `az storage account network-rule list --account-name <name> --resource-group <rg>`. The portal displays network rules under the storage account's **Networking** blade.

IP firewall rules are evaluated before data-plane requests reach the storage account. A request from a blocked IP address receives a 403 (Forbidden) response. IP rules do not apply to the account's management-plane operations (creating or updating the account via ARM), which are governed by Azure RBAC.

### Shared access signatures (SAS)

A **shared access signature** (SAS) is a URI query string that grants limited, time-bound access to storage resources without exposing the account key. You append the SAS token to a resource URL, and clients use that signed URL to access blobs, files, queues, or tables. A SAS specifies permissions (read, write, delete, list), an expiry time, allowed IP addresses, and the protocol (HTTPS or HTTP). See <https://learn.microsoft.com/azure/storage/common/storage-sas-overview>.

There are three types of SAS:

- **Account SAS**: grants access to resources across one or more storage services (Blob, File, Queue, Table). It is signed with the storage account key. See <https://learn.microsoft.com/rest/api/storageservices/create-account-sas>.
- **Service SAS**: grants access to a resource in a single storage service (a blob container, file share, queue, or table). It is signed with the storage account key. A service SAS can be associated with a **stored access policy**, which allows you to revoke or extend the SAS without regenerating the account key. See <https://learn.microsoft.com/rest/api/storageservices/create-service-sas>.
- **User delegation SAS**: grants access to Blob Storage only. It is signed with Microsoft Entra credentials (not the account key), so it does not require the caller to know or store the account key. User delegation SAS is the recommended keyless alternative when Entra-based authorization is available. See <https://learn.microsoft.com/azure/storage/blobs/storage-blob-user-delegation-sas-create-cli>.

**When shared keys are required.** Account SAS and service SAS are signed with the storage account key (key1 or key2). To create or use them, the account must have `allowSharedKeyAccess` set to `true`. When `allowSharedKeyAccess` is `false`, Azure Storage denies all shared-key authorization, including account SAS and service SAS. User delegation SAS still works because it is signed with Entra credentials, not the account key. See <https://learn.microsoft.com/azure/storage/common/shared-key-authorization-prevent>.

This course prefers Entra-based authorization and sets `allowSharedKeyAccess: false` by default. PSRule for Azure rule `Azure.Storage.LocalAuth` flags accounts that allow shared-key access. The A07 optional lab (exercise e04) demonstrates account-key SAS and stored access policies in a time-limited, IP-restricted deployment, with shared keys enabled only in that lab account. All other A07 exercises and drills keep `allowSharedKeyAccess: false`.

### Stored access policies

A **stored access policy** is a container-level or share-level policy that defines a SAS signature's start time, expiry time, and permissions. When you create a service SAS for a blob container or file share, you can reference a stored access policy by name (the `si` query parameter). The SAS inherits the policy's constraints. See <https://learn.microsoft.com/rest/api/storageservices/define-stored-access-policy>.

Stored access policies enable **revocation**. If you create a service SAS that references a policy, you can revoke access by deleting or modifying the policy, without regenerating the account key. A service SAS not associated with a stored access policy cannot be revoked except by regenerating the key it was signed with (which also invalidates every other SAS signed with that key).

Stored access policies apply **only to service SAS**, not to account SAS or user delegation SAS. You create a stored access policy with the CLI (`az storage container policy create` for blobs, `az storage share policy create` for files) or via REST API. The policy is stored in the container or share metadata. See <https://learn.microsoft.com/azure/storage/common/storage-stored-access-policy-define-dotnet>.

### Access keys and key rotation

Every storage account has two access keys (key1 and key2), each a 512-bit shared secret. These keys authorize full access to the account. Any caller with a key can read, write, or delete any object in any service (Blob, File, Queue, Table). See <https://learn.microsoft.com/azure/storage/common/storage-account-keys-manage>.

You rotate keys to limit the exposure window if a key is compromised. Azure provides two keys so you can rotate them without service interruption. The recommended rotation order is:

1. Clients and applications initially use **key1**.
2. You regenerate **key2** (the secondary key). Existing connections using key1 are unaffected because key1 has not changed.
3. You update clients and applications to use the **new key2**. After all clients have switched, no active connection uses key1.
4. You regenerate **key1** (the primary key). Existing connections using the new key2 are unaffected because key2 has not changed.
5. You update clients to use the **new key1**. The rotation cycle is complete, and both keys are fresh.
6. For the next rotation, regenerate key2 first (step 2), because clients are now on key1.

This order ensures that at any moment, one key remains valid and unchanged, so clients do not lose access during the rotation. If you regenerate key1 first (while clients are using key1), those clients immediately lose access until they switch to key2. See <https://learn.microsoft.com/azure/storage/common/storage-account-keys-manage#protect-your-access-keys>.

You list keys with `az storage account keys list` and regenerate a key with `az storage account keys renew --key primary` or `--key secondary` (or `--key-name key1` / `key2`). After regeneration, the key's `value` changes immediately, and any SAS or connection string using the old key becomes invalid.

### SAS query parameters

A SAS token is a query string appended to a storage URL. It contains parameters that the service validates before granting access. Common parameters include:

- **sv** (signedVersion): the SAS version.
- **sp** (signedPermissions): a string of letters indicating permissions. For example, `r` (read), `w` (write), `d` (delete), `l` (list), `a` (add), `c` (create), `u` (update), `p` (process). The exact letters depend on the resource type (blob, container, file, share).
- **se** (signedExpiry): the expiry time in ISO 8601 format (UTC), for example `2026-12-01T18:30:00Z`.
- **st** (signedStart, optional): the start time. The SAS is invalid before this time.
- **sr** (signedResource): the resource type, such as `b` (blob), `c` (container), `bs` (blob snapshot), `f` (file), `s` (share).
- **sip** (signedIP, optional): an IP address or range allowed to use the SAS, for example `203.0.113.5` or `203.0.113.0/24`.
- **spr** (signedProtocol, optional): `https` or `https,http`. When set to `https`, the SAS works only over HTTPS.
- **si** (signedIdentifier, optional): the name of a stored access policy. When present, the SAS inherits the policy's constraints.
- **sig** (signature): the cryptographic signature, computed from the other parameters and the signing key (account key or user delegation key).

You decode a SAS token by inspecting these parameters. The token does not contain the resource URL; it is appended to the URL as a query string. For example, a blob URL with a SAS looks like `https://myaccount.blob.core.windows.net/container/blob.txt?sp=r&se=2026-12-01T18:30:00Z&spr=https&sv=2021-06-08&sr=b&sig=...`.

### User delegation SAS versus account-key SAS

| Feature | Account-key SAS (account or service) | User delegation SAS |
|---------|-------------------------------------|---------------------|
| Signed with | Storage account key (key1 or key2) | Microsoft Entra credentials (a user delegation key obtained via OAuth) |
| Requires `allowSharedKeyAccess` | Yes (must be `true`) | No (works when `allowSharedKeyAccess` is `false`) |
| Services supported | Blob, File, Queue, Table | Blob only |
| Revocation (service SAS only) | Via stored access policy or key regeneration | Revoke the user delegation key or the Entra principal's permissions |
| Use case | Legacy or when Entra is unavailable | Preferred when Entra authorization is available; keyless |

User delegation SAS is recommended when you can use Entra identities. It eliminates the risk of leaking an account key. See <https://learn.microsoft.com/azure/storage/blobs/storage-blob-user-delegation-sas-create-cli> and <https://learn.microsoft.com/azure/storage/common/authorize-data-access>.

## Worked example: Why default action Deny alone is not enough

You set a storage account's `networkAcls.defaultAction` to `Deny`, but you do not add any IP rules or virtual network rules. You expect the account to be locked down. When you try to access a blob from your workstation (IP address not in any allow list), the request succeeds.

This happens because `defaultAction: 'Deny'` without any IP rules does not restrict access in the way you expect. The official network security documentation states that when `defaultAction` is `Deny`, "network access is denied unless network rules specifically grant access." See <https://learn.microsoft.com/azure/storage/common/storage-network-security>. However, the portal and CLI allow setting `defaultAction: 'Deny'` with no rules, and this configuration does not block all access by itself; you must also ensure no other access method (such as an allow-all RBAC assignment, or the bypass setting for trusted services) is granting access.

The correct approach is to set `defaultAction: 'Deny'` **and** add `ipRules` entries for the allowed IP addresses or ranges. If you need to allow trusted Azure services (such as Azure Backup, Azure Site Recovery, or Azure Monitor) to access the account, set `bypass: 'AzureServices'`. Without explicit IP rules or virtual network rules, the account remains accessible from any network when other authorization methods (Entra, SAS, shared key) are accepted.

**The plausible wrong reading.** You might expect that setting `defaultAction: 'Deny'` immediately blocks all network traffic to the account. That is not how it works. The default action is a network-layer policy, but it does not override authentication and authorization. If a caller presents a valid SAS token, Entra credentials, or account key, and the network policy allows the source IP (either explicitly via `ipRules` or implicitly via `bypass`), the request succeeds. To fully restrict access, you must combine network rules with RBAC and disable shared-key access when appropriate.

## Worked example: A SAS token that cannot be revoked

You create a service SAS for a blob container with read and list permissions, valid for 30 days. The SAS is not associated with a stored access policy. After 10 days, you discover that the SAS was leaked. You want to revoke it immediately.

The only way to revoke a service SAS that has no stored access policy is to regenerate the account key it was signed with. When you regenerate the key (say, key1), every SAS signed with that key becomes invalid, including SAS tokens issued for other resources and other callers. This is a broad invalidation. Any application or service using a SAS signed with key1 loses access until you issue a new SAS signed with the regenerated key.

If the service SAS had been created with a stored access policy (by passing `--policy-name` to `az storage container generate-sas` or setting the `si` parameter in the SAS), you could revoke the SAS by deleting or modifying the policy, without regenerating the account key. The official stored access policy documentation states: "You can use a stored access policy to change the start time, expiry time, or permissions for a signature, or to revoke it after it has been issued." See <https://learn.microsoft.com/rest/api/storageservices/define-stored-access-policy>.

**The plausible wrong reading.** You might expect that the Azure portal or CLI has a "revoke SAS" command that invalidates a specific token. That does not exist. SAS revocation works only through stored access policies (for service SAS) or by revoking the signing credential (key regeneration for account-key SAS, or revoking the user delegation key or Entra permissions for user delegation SAS). Without a stored access policy, the SAS remains valid until its expiry time or until you regenerate the key.

## Distinctions worth keeping straight

| Confusion | What separates them |
|-----------|---------------------|
| IP firewall rules vs virtual network rules | IP firewall rules allow or deny traffic by source IPv4 address or CIDR range. Virtual network rules allow traffic from specific VNets and subnets (using service endpoints or private endpoints, taught in A10). Both are part of `networkAcls`, but IP rules do not require a VNet. |
| defaultAction Allow vs Deny | When `defaultAction` is `Allow`, the account accepts requests from any network (IP rules are ignored). When `defaultAction` is `Deny`, only requests matching an IP rule, a virtual network rule, or the bypass setting are permitted. |
| Account SAS vs service SAS | Account SAS grants access across one or more storage services (Blob, File, Queue, Table). Service SAS grants access to a resource in one service (a container, share, queue, or table). Both are signed with the account key. Service SAS can reference a stored access policy; account SAS cannot. |
| Service SAS vs user delegation SAS | Service SAS is signed with the account key and works for Blob, File, Queue, and Table. User delegation SAS is signed with Entra credentials, works for Blob only, and does not require `allowSharedKeyAccess: true`. User delegation SAS is the recommended keyless alternative. |
| Stored access policy | A container-level or share-level policy that defines start time, expiry, and permissions for a service SAS. Stored access policies enable revocation (delete or modify the policy to invalidate the SAS). They apply only to service SAS, not to account SAS or user delegation SAS. |
| Key rotation order | Regenerate the secondary key first (key2), switch clients to it, then regenerate the primary key (key1), and switch clients back. This order ensures one key remains valid at all times, avoiding service interruption. Regenerating key1 first (while clients use key1) causes immediate downtime until clients switch to key2. |
| SAS expiry (se) vs start time (st) | `se` is required; it specifies when the SAS becomes invalid (ISO 8601 UTC, for example `2026-12-01T18:30:00Z`). `st` is optional; if present, the SAS is invalid before this time. Azure checks both against the current time before authorizing a request. |
| signedPermissions (sp) | A string of letters indicating allowed operations. For a blob: `r` (read), `a` (add), `c` (create), `w` (write), `d` (delete), `x` (delete version), `l` (list), `t` (tags), `m` (move), `e` (execute), `i` (set immutability policy), `y` (permanent delete). For a container: `r`, `a`, `c`, `d`, `w`, `l`, `t`, `m`, `e`, `i`, `y`, `f` (filter). The exact set depends on the resource type and service. See <https://learn.microsoft.com/rest/api/storageservices/create-service-sas#specifying-permissions>. |

## Official docs

These are reference, not the reading. The lesson is the reading; the links are where you go to confirm or go deeper.

- [Configure Azure Storage firewalls and virtual networks](https://learn.microsoft.com/azure/storage/common/storage-network-security)
- [Grant limited access to data with shared access signatures (SAS)](https://learn.microsoft.com/azure/storage/common/storage-sas-overview)
- [Create an account SAS](https://learn.microsoft.com/rest/api/storageservices/create-account-sas)
- [Create a service SAS](https://learn.microsoft.com/rest/api/storageservices/create-service-sas)
- [Create a user delegation SAS](https://learn.microsoft.com/azure/storage/blobs/storage-blob-user-delegation-sas-create-cli)
- [Define a stored access policy](https://learn.microsoft.com/rest/api/storageservices/define-stored-access-policy)
- [Manage storage account access keys](https://learn.microsoft.com/azure/storage/common/storage-account-keys-manage)
- [Prevent shared key authorization](https://learn.microsoft.com/azure/storage/common/shared-key-authorization-prevent)
- [az storage account network-rule](https://learn.microsoft.com/cli/azure/storage/account/network-rule)
- [az storage account keys](https://learn.microsoft.com/cli/azure/storage/account/keys)

## Check yourself

1. **A storage account has `defaultAction: 'Deny'` and one IP rule allowing `203.0.113.0/24`. A request from `198.51.100.5` presents a valid SAS token signed with the account key. What happens?**
2. **You create a service SAS for a blob container with `sp=rl` (read and list), `se=2026-12-31T23:59:59Z`, and no stored access policy. The SAS is leaked on day 10. What is the only way to revoke it before the expiry time?**
3. **You have a storage account with `allowSharedKeyAccess: false`. You create a user delegation SAS for a blob. Does the SAS work?**
4. **A service SAS has `si=policy1`. You delete the stored access policy `policy1` from the container. What happens to the SAS?**
5. **Clients use key1. You regenerate key1, then update clients to key2, then regenerate key2. During the window between regenerating key1 and updating clients, what happens to those clients?**

<details>
<summary>Answers</summary>

1. The request is denied (403 Forbidden). The IP firewall evaluates the source IP address before authentication. `198.51.100.5` does not match the allowed range `203.0.113.0/24`, so the request is blocked at the network layer. A valid SAS token does not bypass IP firewall rules. See <https://learn.microsoft.com/azure/storage/common/storage-network-security>.
2. Regenerate the account key the SAS was signed with (key1 or key2). This invalidates every SAS signed with that key, including the leaked token. Without a stored access policy, there is no other way to revoke a service SAS before its expiry. See <https://learn.microsoft.com/azure/storage/common/storage-account-keys-manage>.
3. Yes. User delegation SAS is signed with Entra credentials, not the account key, so it works when `allowSharedKeyAccess` is `false`. Account SAS and service SAS do not work when shared-key access is disabled. See <https://learn.microsoft.com/azure/storage/common/shared-key-authorization-prevent>.
4. The SAS becomes invalid immediately. A service SAS that references a stored access policy inherits the policy's constraints. When you delete or modify the policy, the SAS no longer works. This is how you revoke a service SAS without regenerating the account key. See <https://learn.microsoft.com/rest/api/storageservices/define-stored-access-policy>.
5. They lose access until you update them to key2. The correct rotation order is: regenerate key2 (the secondary key clients are not using), switch clients to key2, then regenerate key1. This ensures one key remains valid at all times. Regenerating the key clients are currently using causes immediate downtime. See <https://learn.microsoft.com/azure/storage/common/storage-account-keys-manage#protect-your-access-keys>.

</details>

## Takeaways

- IP firewall rules restrict access by source IPv4 address or CIDR range. Set `defaultAction: 'Deny'` and add `ipRules` for allowed IPs. Use `bypass: 'AzureServices'` to allow trusted Azure services. IP rules are evaluated before authentication; a blocked IP receives 403 even with a valid SAS or Entra token.
- Account SAS grants access across multiple storage services; service SAS grants access to a resource in one service. Both are signed with the account key and require `allowSharedKeyAccess: true`. User delegation SAS is Blob-only, signed with Entra credentials, and works when `allowSharedKeyAccess` is `false`.
- Stored access policies apply only to service SAS. They define start time, expiry, and permissions, and enable revocation (delete or modify the policy to invalidate the SAS). Account SAS and user delegation SAS cannot reference stored access policies.
- Key rotation order: regenerate the secondary key first (key2), switch clients to it, then regenerate the primary key (key1). This ensures one key remains valid at all times, avoiding service interruption. Regenerating the key clients are using causes immediate downtime.
- SAS query parameters: `sp` (permissions), `se` (expiry), `sr` (resource type), `sip` (allowed IP), `spr` (protocol), `si` (stored access policy), `sig` (signature). Decode a SAS by inspecting these parameters. A SAS without a stored access policy cannot be revoked except by regenerating the signing key.
- This course prefers Entra-based authorization and sets `allowSharedKeyAccess: false` by default. PSRule rule `Azure.Storage.LocalAuth` flags accounts that allow shared-key access. The A07 optional lab (e04) demonstrates account-key SAS in a time-limited, IP-restricted deployment, with shared keys enabled only in that lab account.

## Exercises

| # | Folder | Tag | Size | What |
|---|--------|-----|------|------|
| 1 | e01-storage-ip-firewall | WRITE | S | Allow only your IP: `networkAcls` with `Deny` + `ipRules` + `bypass` |
| 2 | e02-firewall-default-allow | BUG | S | The firewall that lets everyone in: `ipRules` present but `defaultAction: 'Allow'` |
| 3 | e03-stored-access-policy | CLI | S | Revocable SAS with a stored access policy: `az storage container policy create`, then bind a SAS to it (conceptual; shared keys off) |
| 4 | e04-create-and-use-sas | LAB, CLI | M | Optional lab: Create and use an account-key SAS in a time-limited, IP-restricted account with shared keys on. User-delegation SAS contrasted in README. |
| 5 | e05-read-the-sas | PREDICT | S | What can this token do? Decode `sp`/`se`/`sr`/`sip`/`spr`/`si` on fake SAS strings |
| 6 | e06-rotate-and-list-keys | CLI | S | Rotate keys without an outage: `az storage account keys list` and `renew` (secondary first, then primary) |

## Drills

| # | Folder | Skill |
|---|--------|-------|
| 1 | r01-storage-ip-allowlist | Declare a storage account with two `ipRules` entries |
| 2 | r02-generate-blob-sas | Generate a read-only, 1-hour, HTTPS-only blob user delegation SAS with `az storage blob generate-sas --as-user --auth-mode login` |
