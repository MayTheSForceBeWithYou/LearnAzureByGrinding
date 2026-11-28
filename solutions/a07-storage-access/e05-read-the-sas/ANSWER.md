# a07-e05-read-the-sas

Field names: <https://learn.microsoft.com/rest/api/storageservices/create-service-sas>. The `sig` values are fake; these strings cannot authorize anything.

## Token A operations
`sp=r` is Read. `sr=b` is a blob. Source: <https://learn.microsoft.com/rest/api/storageservices/create-service-sas> (Specify permissions / Specify the signed resource).

## Token A expiry
`st=2026-01-01T00:00:00Z` through `se=2026-01-01T04:00:00Z` (four hours).

## Token A IP and protocol
`sip=203.0.113.10` (only that IPv4). `spr=https` (HTTPS only; HTTP is refused).

## Token B policy binding
`si=read1` is the stored-access-policy identifier. Token B has no `sp` or `se` of its own; permissions and expiry come from the policy named `read1`. `sr=c` is a container.

## Token C operations
`sp=rwl` is Read, Write, and List. `sr=c` is a container. `spr=https,http` allows HTTP as well as HTTPS.
