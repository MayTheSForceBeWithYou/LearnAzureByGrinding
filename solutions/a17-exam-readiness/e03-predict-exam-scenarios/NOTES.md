# Notes

**Why it is correct.** Each prediction uses only the constructed fixture plus the Learn pages named in the README (RBAC scope and built-in roles, storage firewall, NSG evaluation and defaults, VM power-state billing, Recovery Services vs Backup vault).

**Numbers / SKUs.** No SKU. Ports: TCP 443. TEST-NET addresses `203.0.113.10` and `198.51.100.24`. Role ids Reader `acdd72a7-3385-48ef-bd42-f606fba81ae7`, Contributor `b24988ac-6180-42a0-ab88-20f7382dd24c`.

**Alternatives.** Effective-security-rules CLI (A10 e03) is the live way to confirm scenario 3; this exercise is offline prediction.

**The usual mistake.** Treating Stopped (allocated) as deallocated, treating Reader as able to create resources, or backing up an Azure VM to a Backup vault.
