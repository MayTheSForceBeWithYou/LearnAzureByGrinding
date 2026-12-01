# Notes

**Why it is correct.** One Linux F1 plan `asp-a14e01-web` (`kind: 'linux'`, `properties.reserved: true`) and one app `app-a14e01-web` on the default `*.azurewebsites.net` host. `httpsOnly`, TLS 1.2, `FtpsOnly`, and `identity.type: 'SystemAssigned'`. No `hostNameBindings`.

**Numbers / SKUs.** F1 Free is $0. Custom domains, custom-domain TLS, slots, and custom backups are not on Free. Learn's F1 Linux Bicep quickstart defaults `linuxFxVersion` to `node|24-lts` (fetched 2026-12-01). The shipped parameter is `NODE|24-lts` (same stack). Confirm live values with `az webapp list-runtimes --os linux`. APIs `Microsoft.Web/serverfarms@2023-12-01`, `Microsoft.Web/sites@2024-04-01` (listed on the 2024-04-01 template pages; compile under Bicep 0.49.2).

**Alternatives.** Windows F1 (`kind` omitted, `reserved` false, `windowsFxVersion` or a Windows stack) is valid if Linux F1 were unsupported; Learn's limits table includes Linux code-only on Free, so Linux is the shipped path.

**The usual mistake.** A custom `hostNameBinding` on F1, omitting `reserved: true` on a Linux plan, or using a runtime string that `az webapp list-runtimes --os linux` does not list.
