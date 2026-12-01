# Notes

**Why it is correct.** VM and disk `zones: ['3']`, output `pinnedZone = '3'`.

**The usual mistake.** Setting `zones` on the VM only, or using `'3'` as a string property under `properties` instead of the resource-level `zones` array.
