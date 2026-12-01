# Notes

**Why it is correct.** The defect was the plan SKU, not the slot resource. Raising the plan to S1 Standard is the smallest change that makes slots legal. The app name, the `staging` slot, HTTPS, TLS 1.2, and FtpsOnly stay.

**Numbers / SKUs.** F1/B1: 0 staging slots. S1: 5. Isolated and Premium also work; tests accept `^(S|P|I)`.

**Alternatives.** Deleting the slot would hide the skill. Scaling only the app and leaving F1 still fails Pester.

**The usual mistake.** Changing the app name, dropping the slot, or adding a PSRule suppression instead of fixing the SKU.
