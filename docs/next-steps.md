# Next steps

**Nothing should be flashed yet.**

## On the unit, with the case open

1. Connect the `J28` UART with an adapter at the board's logic level. Do not power the board from the adapter. The pinout is still unconfirmed. [S13]
2. Capture a full boot log, including the LK messages.
3. If a shell is available, read `/proc/mtd`, `/proc/cmdline`, and the active slot.
4. Copy the partitions and check that each copy can be read back.
5. Compare the table read from the unit with [partitions.md](partitions.md).

## Off the unit

- Keep the boot-log partition map as the working map until that confirmation. [S5]
- Do not prepare an image for flashing until the LK signature check on this unit is known. [S3]
- The build plan for that later image is in [image-build.md](image-build.md).
- A later rootfs has two size limits from the current firmware: the partition is 64 MiB, and the vendor UBI volume capacity is 33013760 bytes. [S3] [S5]
- A first test, if one is ever made, should keep kernel 4.19.205, the FWA505 DTB, the modem firmware, and `mt_wifi`. [S3] [S4] [S7]
- Do not use an NR5103, FWA505v2, or other MT6890 image on this unit. [S1] [S6]

## Keys

Building a kernel or a rootfs does not require the official package passphrase or a private signing key.

The public key can be taken again from the firmware or from the NR5103 GPL tree. [S3] [S6] The passphrase of an official package can be recovered from that package when the package has to be opened. Working copies of those values stay outside this repository.
