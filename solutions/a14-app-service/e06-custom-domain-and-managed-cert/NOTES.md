# Notes

**Why it is correct.** Linux B1 plan and app always. `hostNameBindings` (hostname mapped, no TLS) emits when `deployCustomDomain` is true and `customHostName` is not empty; `Microsoft.Web/certificates` (managed cert) and the SNI binding emit only when `deployManagedCertificate` is also true, in a second deployment. DNS CNAME `az104-lab` → the app's `*.azurewebsites.net` host and TXT `asuid.az104-lab` stay at the student's DNS host; the template never talks to a registrar. Create those records **before** a live `-DeployCustomDomain` run: Learn maps the hostname first (CNAME and `asuid` TXT must resolve), then issues the free managed certificate, then adds the SNI binding. `up.ps1` therefore runs two deployments: hostname binding without TLS, then the certificate and SNI binding.

**Numbers / SKUs.** B1 Basic: custom domains 500, unlimited SNI SSL, managed certificates available. F1: custom domains 0. Live path hostname `az104-lab.skopekreep.com` (subdomain only). Lab switch `-DeployCustomDomain -CustomHostName`. SNI TLS is free; IP-based SSL is Standard+ and is not used.

**Alternatives.** IP-based SSL is Standard or higher and is not used. A Key Vault certificate is a different bind; this exercise grades the App Service managed certificate.

**The usual mistake.** Putting DNS records or skopekreep credentials in the repo, binding the root of `skopekreep.com`, emitting the binding when `customHostName` is empty so a default-host lab deploy tries to create a cert, or putting the certificate and the SNI binding in the first deployment (issuance fails until the hostname is already mapped). Live `-DeployCustomDomain` without the CNAME and `asuid` TXT already in DNS fails certificate issuance.
