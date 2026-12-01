# Notes

**Why it is correct.** The given group is declared with `environmentVariables` `APP_MODE=drill` on the container. Source: <https://learn.microsoft.com/azure/container-instances/container-instances-environment-variables>.

**Numbers / SKUs.** 1 vCPU / 1 GB (ACI group minimum on Learn). Image `mcr.microsoft.com/azuredocs/aci-wordcount:latest`.

**Alternatives.** `secureValue` is for secrets; this drill grades a plain `value`.

**The usual mistake.** Putting the variable on the group instead of the container, or naming it `app_mode`.
