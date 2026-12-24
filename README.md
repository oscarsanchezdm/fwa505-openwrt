# FWA505 and OpenWrt

Working notes on whether a first-generation Zyxel Nebula FWA505 can boot an OpenWrt-like image.

**Nothing in this repository has been tested on the unit.** No image has been flashed, no root shell has been obtained, and the UART console has not been captured. Partition sizes come from a boot log of the studied unit and are the working map. They must be confirmed on the unit, and the partitions must be copied, before anything is written.

## Status

| Topic | Status | Source |
| --- | --- | --- |
| Model | First-generation FWA505, firmware `V1.71(ACKO.0)C0` | [S1], [S2] |
| Vendor system | Vendor OpenWrt `19.07-SNAPSHOT`, Linux `4.19.205` | [S3], [S4] |
| Partition map | Read from a boot log; not yet confirmed with `/proc/mtd` | [S5] |
| Custom OpenWrt image | Not built | |
| Boot of a custom image | Not tested | |
| Official firmware | Included, see `firmware/official/` | [S1] |
| Unpacked firmware | Included in sanitized form, see `firmware/unpacked-1.71/` | [S3] |
| NR5103 GPL archive | Not included | [S6] |

## Documents

- [Status and limits](docs/status.md)
- [Observed hardware](docs/hardware.md)
- [Partitions](docs/partitions.md)
- [Official firmware 1.71](docs/firmware.md)
- [Building an image after the sizes are confirmed](docs/image-build.md)
- [Next steps](docs/next-steps.md)
- [What is not published](docs/privacy.md)
- [Sources](docs/sources.md)

## Sources used throughout

The source ids are defined in [docs/sources.md](docs/sources.md). A claim without a source id is a plan or a limit of this investigation, not a measured result.

Sibling MT6890 boards, including the NR5103, are comparison material only. An image built for another model is not a flash candidate for this FWA505.
