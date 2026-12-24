# Status and limits

Everything here is analysis. **No custom image has been booted.**

## What the sources show

The studied unit runs a vendor system that identifies itself as OpenWrt `19.07-SNAPSHOT` `r0+2128-fdefcff10`, target `mt6890/evb6890v1_64_cpe_nand`, architecture `aarch64_cortex-a55_neon-vfpv4`. [S3] [S4]

The kernel is Linux `4.19.205`, built with OpenWrt GCC 7.5.0 on 12 August 2026. [S4] The C library in the unpacked rootfs is musl. [S3]

Official OpenWrt 25.12.7 publishes these MediaTek targets: `filogic`, `mt7622`, `mt7623`, and `mt7629`. There is no `mt6890` target in that directory. [S10] The mainline Linux MediaTek device-tree makefile checked on 24 December 2026 has no `mt6890` entry. [S11]

The vendor kernel configuration has `CONFIG_MODULES=y`, `CONFIG_MODVERSIONS=y`, and module signature verification unset. A module from the unpacked rootfs reports vermagic `4.19.205 SMP mod_unload modversions aarch64`. [S3]

`/bin/opkg` is present in the firmware, mode `0755` in the squashfs metadata. [S3] Its feed file points at `downloads.openwrt.org` for `19.07-SNAPSHOT` and target `mt6890`. That Packages URL returned HTTP 404 on 24 December 2026. [S3] [S12]

Admin SSH on the studied unit entered ZySH. `cat` and `uname` were rejected. [S9] The vendor preinit script mounts the overlay in RAM. [S3]

## Working assumption

While the vendor kernel is kept, a later image would need that `4.19.205` kernel, the FWA505 DTB, and the vendor modem and Wi-Fi pieces. This is a design constraint drawn from the sources above. It has not been built or booted.

## Not yet shown

- That `/proc/mtd` on the unit matches the boot-log map. [S5]
- Which slot is active now. The 2 July 2026 boot log reported `current_slot=_a` and attached `rootfs_a` from `mtd29`. [S7]
- Whether this unit's LK rejects a boot image or rootfs that does not carry the original signature. The LK binary contains verification strings. The logs available here start after the kernel has started. [S3] [S7]
- That a hybrid image boots, or that modem and Wi-Fi work under it.
- That the official firmware can be restored after a failed test.

## Before any write

1. Confirm `/proc/mtd`, `/proc/cmdline`, and the active slot.
2. Copy the partitions and check that each copy can be read back.
3. Leave `preloader`, `lk`, and `tee` unchanged in a first test.
4. Leave the running slot unchanged.
