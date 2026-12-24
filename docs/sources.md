# Sources

| Id | Source | What it can support |
| --- | --- | --- |
| S1 | Official package `Nebula FWA505_1.71(ACKO.0)C0`, SHA-256 `23a604dccd4a34548adf2cc72668b82522a6a0b8b21a7dfb71e78ceec0e8620a`. Announced by Zyxel on 6 October 2026: https://community.zyxel.com/en/discussion/34257/nebula-fwa505-broadband-router-v1-71-patch-0-firmware-release. The zip is stored in `firmware/official/`. | Package identity, inner file names, release note. |
| S2 | Inner image `171ACKO0C0.bin`, SHA-256 `89ba864aa1793179a36614ac0e8d0a2aea44145145d88a26856d02ba5ba251da`, and its 380-byte `0RDH` header. Public header fields are in `firmware/unpacked-1.71/header-fields.txt`. | Version string, chip id, board id, model id. |
| S3 | Unpacked firmware 1.71, sanitized, in `firmware/unpacked-1.71/`. Rootfs image measurements are in `firmware/unpacked-1.71/rootfs-image.txt`. | Kernel, DTB, rootfs files, upgrade scripts, member sizes, squashfs and UBI sizes. |
| S4 | Kernel version string inside `firmware/unpacked-1.71/boot/Image`, and `/etc/openwrt_release` plus `/etc/banner` in the unpacked rootfs. | Linux 4.19.205, GCC 7.5.0, build time, `Product: NR5103`. |
| S5 | Kernel partition lines from the studied unit, boot of 29 June 2026. Excerpt: [evidence/mtd-partitions-2026-06-29.txt](evidence/mtd-partitions-2026-06-29.txt). The same named ranges were present in the boot logs of 29 June 2026 10:58 and 1 July 2026. The original logs are not published. | Partition names, offsets, and sizes. |
| S6 | NR5103 GPL archive `V4.19(ABYC.6)C0`, SHA-256 `da8779e74e052226aadf5feefb3199c1ccf23327e361d3ec2d0d298b4c47bc6a`. The archive itself is not in this repository. | That a sibling-model source drop exists, and the kernel versions recorded in its makefiles. |
| S7 | Unit boot log of 2 July 2026. Original log not published. Non-identifying kernel lines are quoted in the partition and hardware notes. | UBI attach of `rootfs_a` on `mtd29`, UBI geometry, NAND geometry from the `misc` partition, Wi-Fi chip name `MT7915D`, slot `_a`. |
| S8 | Unit logs that report memory and the modem firmware version. Original logs not published. | `MemTotal`, `SwapTotal`, modem firmware version string. |
| S9 | Admin SSH session on the studied unit. Transcript not published. | The session entered ZySH. `cat` and `uname` were rejected. |
| S10 | https://downloads.openwrt.org/releases/25.12.7/targets/mediatek/ checked on 24 December 2026. | Official OpenWrt 25.12.7 MediaTek targets. |
| S11 | https://raw.githubusercontent.com/torvalds/linux/master/arch/arm64/boot/dts/mediatek/Makefile checked on 24 December 2026. | Mainline MediaTek device-tree makefile, which has no `mt6890` entry. |
| S12 | `http://downloads.openwrt.org/releases/19.07-SNAPSHOT/targets/mt6890/evb6890v1_64_cpe_nand/packages/Packages` checked on 24 December 2026. HTTP status 404. | The vendor `opkg` feed URL in the firmware is not published there. |
| S13 | Board photos of connector `J28`. Photos are not published. | The connector name and that it has four pins. |
| S14 | GitHub documentation on large files, checked on 24 December 2026: https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github and https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-git-large-file-storage. | Why the 5 GB GPL archive is not attached. |

Unit logs stay unpublished because they contain subscriber and device identifiers.
