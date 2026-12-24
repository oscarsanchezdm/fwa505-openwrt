# Observed hardware

Data from the studied first-generation FWA505 and from firmware 1.71. **The UART console has not been opened in a working session.**

## Platform

- The DTB names four `arm,cortex-a55` CPU nodes and compatible `mediatek,mt6890`. [S3]
- Storage is NAND. In the 2 July 2026 boot log, the `misc` partition reports size `0x100000`, erase size `0x40000`, page size `0x1000`, and OOB size `0x40`. [S7]
- The 2 July 2026 boot log reports Wi-Fi chip name `MT7915D`, and the vendor module `mt_wifi` is loaded. [S7] [S3]
- A unit log reports modem firmware `RG500LEUACR04A02M8G_OCPU_50.001.50.001` and the Quectel RG500L function name. [S8]
- A unit log reports `MemTotal` 646616 kB and `SwapTotal` 208892 kB. [S8]
- The firmware DTB model string is `MediaTek evb6890v1_64_cpe_nand`. [S3] It contains more than one memory node, including sizes `0x3e605000` and `0x1e800000`. [S3] Live `MemTotal` is larger than `0x1e800000`. [S8] Which memory map the bootloader finally passes to the kernel has not been measured on UART.

## Boot

The DTB bootargs include `console=ttyS0,921600n1` and `ubi.mtd=28`. [S3] The 2 July 2026 kernel log attached `ubi0` to `mtd29`, name `rootfs_a`. [S7] The LK image in firmware 1.71 contains the strings `bootslot=a` with `ubi.mtd=29`, and `bootslot=b` with `ubi.mtd=42`. [S3] The compiled DTB value `ubi.mtd=28` is not the value used when that log mounted `rootfs_a`.

The firmware banner says `Product: NR5103` and `Version: V1.71(ACKO.0)C0`. [S4] The package header says `chipId` `mt6890`, `boardId` `NR5103`, and `modelId` `05 01 00 05`. [S2] The product name used by Zyxel for this firmware is FWA505. [S1]

## UART

Board photos show a four-pin connector marked `J28`. [S13] Pin order, logic voltage, and whether TX and RX are crossed have not been confirmed with an adapter. The pinout is therefore not recorded as fact.

The DTB console speed is 921600 8N1. [S3]

## Current access

Admin SSH entered ZySH, and commands such as `cat` and `uname` were rejected. [S9] That session cannot read `/proc/mtd` or copy partitions.
