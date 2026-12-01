# Notes

**Why it is correct.** Linux B1s VM on `vnet-a12e01-*` (`10.12.0.0/16`), Canonical Ubuntu 22.04 LTS gen2, SSH-key auth from the `sshPublicKey` parameter, no public IP, 32 GB `disk-a12e01-data` attached, DevTest Labs auto-shutdown at 1900 Pacific Standard Time.

**Numbers / SKUs.** `Standard_B1s`, OS disk Standard_LRS, data disk 32 GB Standard_LRS. Image `Canonical:0001-com-ubuntu-server-jammy:22_04-lts-gen2:latest`.

**Alternatives.** A public IP would work for SSH from the internet; this unit keeps lab VMs private. Password auth is off.

**The usual mistake.** Putting an SSH public key in the file, adding a public IP, or using Eastern Standard Time for the schedule (this exercise grades Pacific).
