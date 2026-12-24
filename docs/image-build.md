# Building an OpenWrt image after the sizes are confirmed

This is a build plan. **No image described here has been built, signed, or booted.** The partition sizes below are the working map from the boot log. They have to match `/proc/mtd` on the unit before any image is treated as a flash candidate. [S5]

Official OpenWrt 25.12.7 has no `mt6890` target, and the mainline MediaTek device-tree makefile checked on 24 December 2026 has no `mt6890` entry. [S10] [S11] The image therefore cannot be produced by selecting a stock OpenWrt device profile. It has to be assembled for this board.

## 1. Confirm the inputs

Do this on the unit, and keep the copies off the unit:

1. Read `/proc/mtd` and compare every name, offset, and size with [partitions.md](partitions.md). [S5]
2. Read `/proc/cmdline` and the active slot. The 2 July 2026 log used slot `_a` and `mtd29`. That slot may have changed since then. [S7]
3. Copy the partitions, including `preloader`, `lk_a`, `lk_b`, `tee_a`, `tee_b`, `boot_a`, `boot_b`, `rootfs_a`, `rootfs_b`, `rootfs_sig_a`, and `rootfs_sig_b`.
4. From the UART boot log, record whether LK accepts the current boot image and rootfs signature. The LK binary contains verification strings. The logs used so far start after the kernel has started, so this result is still unknown. [S3] [S7]

If the live map differs from the working map, stop and rewrite the size limits from the live map. Do not reuse the numbers in this note.

## 2. Keep the pieces that this kernel already boots

A first image should reuse the vendor pieces that the unit already runs:

| Piece | Why it stays | Source |
| --- | --- | --- |
| Kernel `4.19.205` and the FWA505 DTB | This is the kernel and device tree in firmware 1.71. The NR5103 GPL tree is not this kernel: its `mt6890` makefile says `4.19.98`, and its kernel tree says `4.19.190`. | [S3] [S4] [S6] |
| `boot-verified.img` | It already packages that kernel and DTB as an Android boot image. | [S3] |
| Modem, DSP, and MCU firmware members | The modem is a Quectel RG500L, reached through the vendor stack. | [S3] [S8] |
| `mt_wifi.ko` and the other `4.19.205` modules | Modules must match vermagic `4.19.205 SMP mod_unload modversions aarch64`. Module signature checking is unset, but `CONFIG_MODVERSIONS=y`. | [S3] |
| `preloader`, `lk`, and `tee` | These are outside a first userspace image. Replacing them is a separate and riskier change. | [S3] |

The DTB bootargs name `root=/dev/ubiblock0_0` and `rootfstype=squashfs`. LK supplies the slot-specific `ubi.mtd=` value. A first image should keep that root layout. [S3] [S7]

## 3. Build the root filesystem

The vendor kernel has `CONFIG_SQUASHFS=y`, `CONFIG_SQUASHFS_XZ=y`, `CONFIG_MTD_UBI=y`, and `CONFIG_MTD_UBI_BLOCK=y`. [S3] The firmware 1.71 rootfs is an xz squashfs inside UBI volume 0, named `rootfs`. [S3] [S7]

Build steps, after the size check:

1. Start from the sanitized firmware 1.71 rootfs in `firmware/unpacked-1.71/rootfs/`, or from a smaller OpenWrt userspace that still runs on this musl `aarch64` system. [S3] [S4]
2. Keep the vendor kernel modules, the modem control programs, and `mt_wifi`. A package built for another kernel will not load. [S3]
3. Create an xz squashfs. The vendor squashfs uses a 262144-byte block size. [S3]
4. Wrap that squashfs in a UBI image with the geometry the kernel reported for `rootfs_a`: PEB 262144 bytes, LEB 253952 bytes, minimum I/O 4096 bytes, VID header offset 4096, data offset 8192. [S7]
5. Put the squashfs in volume 0, named `rootfs`, so the kernel can create `ubiblock0_0`. [S3] [S7]

Size limits, if the confirmed map still matches the boot log:

- `rootfs_a` and `rootfs_b` are 64 MiB each. [S5]
- The vendor UBI image is 34603008 bytes, and its `rootfs` volume capacity is 33013760 bytes. [S3]
- The vendor squashfs is 32749582 bytes, so that volume has 264178 bytes free. [S3]
- A larger rootfs can use more of the 64 MiB partition only if the UBI image is rebuilt for that larger size. The live partition has 256 PEBs. [S7]

The live UBI reports 2 user volumes. The boot log identifies volume 0 as `rootfs`. The name of the second volume was not printed in the log excerpts used here. [S7] Do not invent that volume name when rebuilding the image. Read it from the unit first.

The vendor system mounts its overlay in RAM, so a rebuilt rootfs should not assume that configuration written to the overlay will survive a reboot. [S3] Persistent data on this firmware lives in `user_data`, in the volumes `customer`, `data`, and `xlog`. [S7]

## 4. What the build cannot finish yet

The package members are named `*-verified`, and the package contains `root_ro.sig`. [S3] The public key in the firmware can check a signature. It cannot create one. [S3] [S6]

This repository does not contain the private signing key, and it does not document a way around the LK check. Until the UART log shows whether this unit enforces that check, a rebuilt rootfs is only a file. It is not a bootable firmware.

Rebuilding the kernel itself is also unfinished. The materials here include the running kernel configuration and the firmware DTB, but not a source tree that matches `4.19.205`. [S3] [S4] [S6] A new module can be built only against that exact kernel.

## 5. After an image exists

Writing it is a later step, and only after the checks in section 1. The vendor upgrade script writes the inactive slot and leaves the running slot in place. [S3] A first test, if one is ever made, should follow that slot rule and should not write `preloader`, `lk`, or `tee`.

The official 1.71 package remains the restore image for this model. [S1] Whether that restore works after a failed custom boot has not been tested.
