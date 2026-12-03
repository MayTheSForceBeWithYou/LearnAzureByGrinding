# a14-e07-no-domain-alternative-path `[PORTAL]` `[CLI]` (S)

## Goal

No custom domain. Confirm TLS on the default `*.azurewebsites.net` host, walk an Azure DNS public zone `lagb-a14.net` **without** registrar delegation, and configure App Service backup from the CLI. Record what you did in `ANSWER.md`. Do not change `main.bicep`. Do not put a SAS token, storage URL, or secret in any file.

This is the SPEC A14 **alternative path** for learners who do not own a domain. The live custom-domain path is e06 (`az104-lab.skopekreep.com`).

## Constraints

- **Default host TLS.** In the portal, open an App Service (F1 from e01 is enough). Under TLS/SSL settings, confirm HTTPS Only and minimum TLS **1.2** (or **1.3**). The platform wildcard already covers `*.azurewebsites.net`; no custom certificate is required. Source: <https://learn.microsoft.com/azure/app-service/overview-tls> (TLS/SSL certificates on App Service: "Azure-managed domains (such as `*.azurewebsites.net`) are automatically secured with default certificates").
- **Azure DNS without delegation.** Create a public zone named `lagb-a14.net`. Do **not** copy its name servers to a registrar. Records are visible in the portal; the internet will not resolve the zone until NS records are delegated. Creating a zone without delegation: <https://learn.microsoft.com/azure/dns/dns-delegate-domain-azure-dns>.
- **Optional cheap third-party domain.** Azure DNS does not sell domains. If you want a live mapping later, buy a cheap name at a registrar and then delegate. Official DNS FAQ / pricing: <https://azure.microsoft.com/pricing/details/dns/>.
- **Backup is CLI.** Custom backup needs a storage container URL **with a SAS token**. That value is a secret: generate it at runtime, pass it as `--container-url`, never commit it. Source: <https://learn.microsoft.com/cli/azure/webapp/config/backup#az-webapp-config-backup-create> (`--container-url`: "URL with SAS token to the blob storage container") and <https://learn.microsoft.com/azure/app-service/manage-backup> (Custom backups require an Azure Storage account that supports SAS-based authorization; Managed Identity is not supported for App Service backup).
- **Backup tier.** Back up and restore is supported in the **Basic, Standard, Premium, and Isolated** tiers, not Free. Source: <https://learn.microsoft.com/azure/app-service/manage-backup> (opening paragraph). Use a B1 app (e06 lab) or scale an F1 plan up only if you actually run the command; tear down the same day. An empty paid plan still bills.
- Do not invent CLI JSON. Do not change `main.bicep`.

Required `ANSWER.md` headings (exact lines):

- `## Default host TLS`
- `## Azure DNS zone without delegation`
- `## Optional third-party domain`
- `## Backup CLI command`
- `## Storage and SAS`

**Azure DNS public zone fee (USD, Retail Prices API, queried 2026-12-01 03:39:42 UTC).** Public DNS is a global meter (`armRegionName` is `Zone 1` / empty, not `eastus`). Official page: [Azure DNS](https://azure.microsoft.com/pricing/details/dns/). Filter: `serviceName eq 'Azure DNS' and meterName eq 'Public Zone'`. Meter **Public Zone**, sku Public: **$0.50** per zone per month (first 25); additional zones **$0.10**. The zone bills even with zero queries and even without delegation. Delete the zone the same day.

## Verify

From this folder: `pwsh -File ../../../scripts/check.ps1`. That grades *your* work (`ANSWER.md` headings). `verify-all.ps1` is the author tool; an untouched `[PORTAL]` starter is supposed to **pass** it (`docs/AUTHORING-INFRA.md` section 7, verify-all rules: PREDICT, EXPLAIN, WHATIF, and PORTAL starters pass any shipped Pester).
