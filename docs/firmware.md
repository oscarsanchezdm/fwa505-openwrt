# Official firmware 1.71

Package: `Nebula FWA505_1.71(ACKO.0)C0`. [S1]

- Zip SHA-256: `23a604dccd4a34548adf2cc72668b82522a6a0b8b21a7dfb71e78ceec0e8620a`
- Inner image `171ACKO0C0.bin` SHA-256: `89ba864aa1793179a36614ac0e8d0a2aea44145145d88a26856d02ba5ba251da`
- The zip also contains `Firmware_V1.71(P0)C0.pdf` and `FWA505_V1.71(ACKO.0)C0-foss.pdf`. [S1]

The zip is in `firmware/official/`. Zyxel announced this version for the first-generation FWA505 on 6 October 2026. [S1] The FWA505v2 uses a different version string, `V1.71(ACRH.0)C0`, and is a different product. That package is not in this repository.

The inner image is an encrypted `0RDH` container. After it is opened, the payload is a tar of the members below. The package passphrase is not stored in this repository. [S2] [S3]

The header identifies chip `mt6890` and still carries board id `NR5103`. The version string is `V1.71(ACKO.0)C0`. [S2]

## Members and destination partitions

Each member is smaller than the matching partition in the working map. [S3] [S5]

| Member | Bytes | Partition | Capacity |
| --- | ---: | --- | ---: |
| `preloader_evb6890v1_64_cpe_nand.bin` | 244872 | `preloader` | 4 MiB |
| `MCF_OTA_1.img` | 120 | `mcf1_a` / `mcf1_b` | 8 MiB |
| `MCF_OTA_2.img` | 31524 | `mcf2_a` / `mcf2_b` | 8 MiB |
| `modem-verified.img` | 34142224 | `md1img_a` / `md1img_b` | 80 MiB |
| `dsp-verified.bin` | 5957136 | `md1dsp_a` / `md1dsp_b` | 10 MiB |
| `spmfw-verified.img` | 13808 | `spmfw_a` / `spmfw_b` | 1 MiB |
| `pi_img-verified.img` | 4688 | `pi_img_a` / `pi_img_b` | 1 MiB |
| `dpm-verified.img` | 150448 | `dpm_a` / `dpm_b` | 1 MiB |
| `medmcu-verified.img` | 143904 | `medmcu_a` / `medmcu_b` | 1 MiB |
| `sspm-verified.img` | 386672 | `sspm_a` / `sspm_b` | 2 MiB |
| `mcupm-verified.img` | 403568 | `mcupm_a` / `mcupm_b` | 2 MiB |
| `lk-verified.img` | 761136 | `lk_a` / `lk_b` | 2 MiB |
| `tee-verified.img` | 212096 | `tee_a` / `tee_b` | 1 MiB |
| `boot-verified.img` | 8214144 | `boot_a` / `boot_b` | 32 MiB |
| `root_ro.sig` | 3680 | `rootfs_sig_a` / `rootfs_sig_b` | 1 MiB |
| `ubi-rootfs.squashfs` | 34603008 | `rootfs_a` / `rootfs_b` | 64 MiB |
| `loader_ext-verified.img` | 44656 | `loader_ext_a` / `loader_ext_b` | 1 MiB |

The vendor upgrade script writes the preloader at offset 256 KiB. [S3] The preloader image still fits in the 4 MiB partition.

`ubi-rootfs.squashfs` is listed here for size only. It is not stored in the unpacked tree, because the root filesystem inside it contains credential material. See [privacy.md](privacy.md).

## Boot and rootfs

`boot-verified.img` starts with the Android boot magic `ANDROID!`. The compressed kernel is 8083255 bytes. The DTB is inside that boot image. [S3] The kernel image identifies itself as Linux 4.19.205. [S4]

The UBI image is 132 blocks of 256 KiB, 34603008 bytes. Volume 0 is named `rootfs` and holds an xz squashfs of 32749582 bytes. The volume capacity is 33013760 bytes. [S3] The 64 MiB partition is larger than that 33 MiB UBI image. On the unit, the kernel sees the whole 64 MiB partition. [S7]

The extracted rootfs is about 133 MiB before the sanitizing removals. The vendor overlay is mounted in RAM. [S3]

## A/B upgrade script

`/lib/upgrade/bootctrl.sh` in firmware 1.71 writes the inactive slot, copies across members that the package does not replace, and then updates the slot information. [S3] This describes the vendor script. **No custom upgrade has been run.**

## Signature strings

The member names end in `-verified`, and the package contains `root_ro.sig`. [S3] The LK binary contains strings for verified boot loading and rootfs signature verification. [S3] The unit logs used here start at kernel boot, so they do not show the result of that check. [S7]

The public key `/etc/pubKey.pem` in the unpacked rootfs matches `openwrt/target/linux/mt6890/image/pubKey.pem` in the NR5103 GPL tree. Both files have MD5 `ed0129f3d23d98536a8d6c49763014de`. [S3] [S6] A public key can check a signature. It cannot create one.

## NR5103 GPL archive

The archive SHA-256 is `da8779e74e052226aadf5feefb3199c1ccf23327e361d3ec2d0d298b4c47bc6a`. [S6] It is a platform source drop for the NR5103, not an FWA505 build.

Two kernel versions appear in that archive: [S6]

- `openwrt/target/linux/mt6890/Makefile` sets `LINUX_VERSION:=4.19.98`.
- `mtk/ext_kernel-4.19/Makefile` sets `VERSION = 4`, `PATCHLEVEL = 19`, `SUBLEVEL = 190`.
- `openwrt/include/kernel-version.mk` sets the 4.19 version suffix to `.190`.

The archive is about 4.8 GiB. GitHub rejects a regular Git file above 100 MiB, and Git LFS on GitHub Free and Pro accepts at most 2 GB per file. [S14] The archive is therefore not attached. It also contains private signing-key files, which this repository does not publish.
