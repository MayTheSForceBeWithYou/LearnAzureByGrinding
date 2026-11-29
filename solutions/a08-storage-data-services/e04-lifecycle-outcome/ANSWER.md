# a08-e04-lifecycle-outcome

Policy actions: `tierToCool` 30, `tierToArchive` 90, `delete` 365 (`daysAfterModificationGreaterThan`) on `baseBlob`; `version.delete` at 14 (`daysAfterCreationGreaterThan`). Prefix `logs/` only. Source: <https://learn.microsoft.com/azure/templates/microsoft.storage/storageaccounts/managementpolicies>

## logs/app.log at 10 days
**Hot.** Age 10 is below the cool threshold of 30 days, so no baseBlob action has fired.

## logs/app.log at 45 days
**Cool.** 45 is greater than 30 (tierToCool) and less than 90 (tierToArchive).

## logs/app.log at 100 days
**Archive.** 100 is greater than 90 (tierToArchive) and less than 365 (delete).

## logs/app.log at 400 days
**deleted.** 400 is greater than 365 (`baseBlob.delete`).

## data/app.log at 100 days
**Hot.** Prefix is `data/`, which does not match `logs/`, so no rule applies.

## logs/app.log previous version at 20 days
**deleted.** `version.delete.daysAfterCreationGreaterThan` is 14; this version is 20 days old.
