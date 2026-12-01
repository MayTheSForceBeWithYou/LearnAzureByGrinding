# Notes

**Why it is correct.** VM size `Standard_B2s`, data disk `StandardSSD_LRS` 128 GB. Both stay in zone 1 so the attach remains valid.

**Numbers / SKUs.** Starter was `Standard_B1s` + `Standard_LRS` 32 GB. Target is `Standard_B2s` + `StandardSSD_LRS` 128 GB.

**Alternatives.** Premium SSD (`Premium_LRS`) would also change the SKU but this exercise grades Standard SSD. Do not drop the `zones` array.

**The usual mistake.** Changing only the VM size, or expanding the disk without switching `sku.name` to `StandardSSD_LRS`, or putting the disk in a different zone than the VM.
