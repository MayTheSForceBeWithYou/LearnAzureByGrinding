# Constructed SAS query strings (no account, no keys)

Field names follow the service SAS reference:
<https://learn.microsoft.com/rest/api/storageservices/create-service-sas>
(`sv`, `st`, `se`, `sp`, `sr`, `sip`, `spr`, `si`, `sig`).

All `sig` values are fake. These strings cannot authorize anything.

## Token A

```
sv=2023-11-03&st=2026-01-01T00:00:00Z&se=2026-01-01T04:00:00Z&sr=b&sp=r&sip=203.0.113.10&spr=https&sig=NOTAREALSIGNATUREA
```

## Token B

```
sv=2023-11-03&si=read1&sr=c&sig=NOTAREALSIGNATUREB
```

## Token C

```
sv=2023-11-03&st=2026-06-01T00:00:00Z&se=2026-06-02T00:00:00Z&sr=c&sp=rwl&spr=https,http&sig=NOTAREALSIGNATUREC
```
