# Notes

**Why it is correct.** The given app (`appName` on existing `planName`) sets `httpsOnly: true` and `minTlsVersion: '1.3'`. TLS 1.3 is fully supported on App Service.

**Numbers / SKUs.** Minimum inbound TLS 1.3. Default for new apps is 1.2. Source: <https://learn.microsoft.com/azure/app-service/overview-tls>.

**Alternatives.** Portal TLS/SSL settings and `az webapp config set --min-tls-version 1.3 --https-only true` do the same live. This drill is Bicep.

**The usual mistake.** Leaving `minTlsVersion` at 1.2, or hard-coding the app name instead of `appName`.
