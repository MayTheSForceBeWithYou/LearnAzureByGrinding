# Notes

**Why it is correct.** The given S1 plan (`planName`) is Linux Standard with `sku.capacity: 3`.

**Numbers / SKUs.** S1 Standard scale-out maximum is 10 dedicated instances. Capacity 3 is inside that cap.

**Alternatives.** Scale-out can also be `az appservice plan update --number-of-workers 3`. This drill is Bicep.

**The usual mistake.** Changing `sku.name` off S1, or using capacity 2 (that value is the e02 exercise, not this drill).
