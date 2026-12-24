# What is not published

This repository is public. The notes describe the model and the firmware. They do not publish identifiers of the studied unit.

The official encrypted firmware zip is included because it is the vendor release package used for this analysis. [S1] The unpacked tree is sanitized. The following are not included:

- original logs, syslog archives, or console captures
- serial number, MAC addresses, IMEI, IMSI, ICCID, or SIM data
- LAN addresses
- `/etc/shadow`
- the private key file `etc/cert/cserver.org.key`
- `ubi-rootfs.squashfs`, because it contains the two files above
- the firmware package passphrase
- private signing keys
- the NR5103 GPL archive
- board photos

In the sanitized rootfs, the password option in `etc/config/rpcd` is redacted, and non-empty `WPAPSK` values in the MediaTek Wi-Fi profile files are redacted. Some binaries still contain the text `BEGIN RSA PRIVATE KEY` as a format string. Those strings are not key files.

Partition sizes and firmware member names do not identify the unit. The firmware and GPL hashes identify files released by the vendor.
