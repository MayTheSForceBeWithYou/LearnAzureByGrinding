# a14-e07-no-domain-alternative-path

No live capture. No SAS token, storage URL, or secret is recorded here.

## Default host TLS
On an App Service that uses only `*.azurewebsites.net`, the portal TLS/SSL settings show HTTPS Only and a minimum TLS of 1.2 (1.3 is also valid). The platform already presents a wildcard certificate for Azure-managed domains, so no custom certificate is required. Source: <https://learn.microsoft.com/azure/app-service/overview-tls> (TLS/SSL certificates on App Service; TLS 1.3 is fully supported).

## Azure DNS zone without delegation
In the portal, create a public DNS zone named `lagb-a14.net`. Add a record (for example a TXT at `@`) so the record set is visible in the zone blade. Do **not** copy the Azure name servers to a registrar. The records stay visible in Azure; the public internet does not resolve `lagb-a14.net` until NS records are delegated. Source: <https://learn.microsoft.com/azure/dns/dns-delegate-domain-azure-dns>. The zone still bills: Public Zone **$0.50**/month (Retail Prices API, 2026-12-01 03:39:42 UTC, `serviceName eq 'Azure DNS' and meterName eq 'Public Zone'`). Delete the zone the same day.

## Optional third-party domain
Skip unless you want a live custom hostname later. Azure DNS does not sell domains. A cheap name from a registrar can be delegated to the Azure name servers after the zone exists. Pricing FAQ: <https://azure.microsoft.com/pricing/details/dns/>. This path is optional; the default `*.azurewebsites.net` host is enough for the rest of A14.

## Backup CLI command
Custom backup is CLI because `--container-url` is a storage URL plus SAS, which is a secret. Shape only (no token):

`az webapp config backup create --resource-group <rg> --webapp-name <app> --backup-name <name> --container-url <sas-url-not-committed>`

Reference: <https://learn.microsoft.com/cli/azure/webapp/config/backup#az-webapp-config-backup-create>. Schedule uses `az webapp config backup update` with `--frequency` / `--retention` and the same container URL. Back up and restore requires **Basic, Standard, Premium, or Isolated** (not Free). Source: <https://learn.microsoft.com/azure/app-service/manage-backup>.

## Storage and SAS
Custom backups need an Azure Storage account in the same subscription that supports SAS-based authorization. Managed Identity is not supported for App Service backup. Generate a container SAS at runtime; pass it as `--container-url`; never write it to a file in this repo. Source: <https://learn.microsoft.com/azure/app-service/manage-backup> (Create a custom backup).
