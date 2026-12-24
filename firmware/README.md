# Firmware files

`official/Nebula FWA505_1.71(ACKO.0)C0.zip` is the vendor package for the first-generation FWA505. SHA-256 `23a604dccd4a34548adf2cc72668b82522a6a0b8b21a7dfb71e78ceec0e8620a`. Source: [S1] in [docs/sources.md](../docs/sources.md).

`unpacked-1.71/` is that package after the encrypted container was opened. The tree is sanitized. See `unpacked-1.71/SANITIZED.txt` and [docs/privacy.md](../docs/privacy.md). `unpacked-1.71/rootfs-image.txt` records the squashfs and UBI sizes of the omitted rootfs image.

The NR5103 GPL archive is not stored here. It is larger than GitHub's file-size limits, and it contains private signing-key files. Its SHA-256 is `da8779e74e052226aadf5feefb3199c1ccf23327e361d3ec2d0d298b4c47bc6a`. [S6] [S14]

Nothing in this directory has been flashed to the unit.
