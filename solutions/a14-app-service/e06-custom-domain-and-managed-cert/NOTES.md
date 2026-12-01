# Notes

**Why it is correct.** Linux B1 plan and app always. `hostNameBindings` and `Microsoft.Web/certificates` (managed cert, SNI) emit only when `customHostName` is not empty. DNS CNAME and `asuid.az104-lab` TXT stay at the student's DNS host; the template never talks to a registrar.

**Numbers / SKUs.** B1 Basic: custom domains 500, unlimited SNI SSL, managed certificates available. F1: custom domains 0. Live path hostname `az104-lab.skopekreep.com` (subdomain only). Lab switch `-DeployCustomDomain -CustomHostName`.

**Alternatives.** IP-based SSL is Standard or higher and is not used. A Key Vault certificate is a different bind; this exercise grades the App Service managed certificate.

**The usual mistake.** Putting DNS records or skopekreep credentials in the repo, binding the root of `skopekreep.com`, or emitting the binding when `customHostName` is empty so a default-host lab deploy tries to create a cert.
