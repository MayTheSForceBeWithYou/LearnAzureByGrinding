# Constructed blob inventory (no account, no keys)

Assume every object is a **block blob**, currently in the **Hot** tier unless a rule has already moved or deleted it. "Age" for `baseBlob` actions is days since **last modification**. "Age" for `version` actions is days since that **version was created**. Prefix matching is a string prefix on the blob name.

| Blob name | Kind | Age (days) |
|---|---|---|
| `logs/app.log` | current base blob | 10 |
| `logs/app.log` | current base blob | 45 |
| `logs/app.log` | current base blob | 100 |
| `logs/app.log` | current base blob | 400 |
| `data/app.log` | current base blob | 100 |
| `logs/app.log` | previous version | 20 |
