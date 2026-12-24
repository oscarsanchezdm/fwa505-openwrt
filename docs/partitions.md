# Partitions

Working map from the studied unit. The kernel printed `Creating 50 MTD partitions on "MTK-Nand"` and then 49 named ranges, `mtd0` through `mtd48`. [S5] The same named ranges appear in the boot logs of 29 June 2026 and 1 July 2026. The names match `/etc/setup_link.sh` in firmware 1.71. [S3]

**This table has not been confirmed with `/proc/mtd`.** It must be read again on the unit before anything is written.

The named ranges end at `0x3fe80000`. After `user_data`, `0x180000` bytes remain before `0x40000000`. Those bytes have no name in the printed lines, although the kernel announced 50 partitions. [S5]

The excerpt of the kernel lines is in [evidence/mtd-partitions-2026-06-29.txt](evidence/mtd-partitions-2026-06-29.txt).

| mtd | name | start | size |
| --- | --- | --- | ---: |
| 0 | preloader | `0x00000000` | 4 MiB |
| 1 | preloader_backup | `0x00400000` | 2 MiB |
| 2 | proinfo | `0x00600000` | 1 MiB |
| 3 | misc | `0x00700000` | 1 MiB |
| 4 | para | `0x00800000` | 1 MiB |
| 5 | expdb | `0x00900000` | 20 MiB |
| 6 | nvcfg | `0x01d00000` | 32 MiB |
| 7 | nvdata | `0x03d00000` | 32 MiB |
| 8 | protect1 | `0x05d00000` | 8 MiB |
| 9 | protect2 | `0x06500000` | 8 MiB |
| 10 | mcf1_a | `0x06d00000` | 8 MiB |
| 11 | mcf2_a | `0x07500000` | 8 MiB |
| 12 | mcf1_b | `0x07d00000` | 8 MiB |
| 13 | mcf2_b | `0x08500000` | 8 MiB |
| 14 | seccfg | `0x08d00000` | 1 MiB |
| 15 | boot_para | `0x08e00000` | 2 MiB |
| 16 | nvram | `0x09000000` | 32 MiB |
| 17 | md1img_a | `0x0b000000` | 80 MiB |
| 18 | md1dsp_a | `0x10000000` | 10 MiB |
| 19 | spmfw_a | `0x10a00000` | 1 MiB |
| 20 | pi_img_a | `0x10b00000` | 1 MiB |
| 21 | dpm_a | `0x10c00000` | 1 MiB |
| 22 | medmcu_a | `0x10d00000` | 1 MiB |
| 23 | sspm_a | `0x10e00000` | 2 MiB |
| 24 | mcupm_a | `0x11000000` | 2 MiB |
| 25 | lk_a | `0x11200000` | 2 MiB |
| 26 | tee_a | `0x11400000` | 1 MiB |
| 27 | boot_a | `0x11500000` | 32 MiB |
| 28 | rootfs_sig_a | `0x13500000` | 1 MiB |
| 29 | rootfs_a | `0x13600000` | 64 MiB |
| 30 | md1img_b | `0x17600000` | 80 MiB |
| 31 | md1dsp_b | `0x1c600000` | 10 MiB |
| 32 | spmfw_b | `0x1d000000` | 1 MiB |
| 33 | pi_img_b | `0x1d100000` | 1 MiB |
| 34 | dpm_b | `0x1d200000` | 1 MiB |
| 35 | medmcu_b | `0x1d300000` | 1 MiB |
| 36 | sspm_b | `0x1d400000` | 2 MiB |
| 37 | mcupm_b | `0x1d600000` | 2 MiB |
| 38 | lk_b | `0x1d800000` | 2 MiB |
| 39 | tee_b | `0x1da00000` | 1 MiB |
| 40 | boot_b | `0x1db00000` | 32 MiB |
| 41 | rootfs_sig_b | `0x1fb00000` | 1 MiB |
| 42 | rootfs_b | `0x1fc00000` | 64 MiB |
| 43 | loader_ext_a | `0x23c00000` | 1 MiB |
| 44 | loader_ext_b | `0x23d00000` | 1 MiB |
| 45 | raw1 | `0x23e00000` | 2 MiB |
| 46 | raw2 | `0x24000000` | 2 MiB |
| 47 | qraw | `0x24200000` | 3 MiB |
| 48 | user_data | `0x24500000` | 441.5 MiB |

`user_data` runs from `0x24500000` to `0x3fe80000`, 462946304 bytes. [S5]

Sizes in the table are the differences of those offsets. A size printed by a mounted filesystem is not the MTD capacity.

## What the running kernel reported

On 2 July 2026: [S7]

- `ubi0` attached `mtd29`, name `rootfs_a`, size 64 MiB.
- 256 good blocks, 0 bad blocks, erase block 256 KiB, LEB 253952 bytes.
- Volume 0 is named `rootfs` and was used as the root filesystem through `ubiblock0_0`.
- `ubi1` attached `mtd48`, name `user_data`. The log prints the size as 441 MiB.
- `user_data` mounted volumes named `customer`, `data`, and `xlog`.

`/etc/setup_link.sh` links `boot`, `rootfs`, `lk`, and the other A/B names from `bootslot=` on the kernel command line. [S3] The 2 July 2026 log reported `current_slot=_a`. [S7] The current slot has to be read again before any write.
