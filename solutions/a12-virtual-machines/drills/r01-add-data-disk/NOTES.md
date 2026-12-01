# Notes

**Why it is correct.** Empty 16 GB `Microsoft.Compute/disks` named `disk-a12r01-data`, attached at LUN 0.

**Numbers / SKUs.** 16 GB, `Standard_LRS`.

**The usual mistake.** Setting `createOption: Empty` on the VM dataDisks array without a separate disk resource, or naming the disk without the `disk-a12r01-` prefix.
