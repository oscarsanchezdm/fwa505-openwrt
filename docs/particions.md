# Particions

Mapa de treball tret del log d’arrencada de la unitat estudiada. El kernel imprimeix `Creating 50 MTD partitions on "MTK-Nand"` i tot seguit 49 intervals amb nom, de `mtd0` a `mtd48`. Tres arrencades, del 29 de juny i de l’1 de juliol de 2026, mostren la mateixa taula. Els noms coincideixen amb `/etc/setup_link.sh` del firmware 1.71.

**Aquesta taula encara no s’ha confirmat amb `/proc/mtd`.** Abans de gravar res, cal tornar-la a llegir a la unitat.

La NAND mapejada arriba a `0x3fe80000`, uns 1022,5 MiB. Després de `user_data` queden `0x180000` bytes, 1,5 MiB, fins a 1 GiB. Aquest tros no té nom a les línies del log, tot i que el kernel anuncia 50 particions.

| mtd | nom | inici | mida |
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
| 48 | user_data | `0x24500000` | 441,5 MiB |

`user_data` va de `0x24500000` a `0x3fe80000`, 462946304 bytes.

## El que confirma el kernel en marxa

Als logs del 29 de juny i del 2 de juliol de 2026:

- `ubi0` s’enganxa a `mtd29`, nom `rootfs_a`, mida 64 MiB.
- 256 blocs bons, 0 de dolents, bloc de 256 KiB, LEB de 253952 bytes.
- El volum 0 es diu `rootfs` i es fa servir com a arrel, via `ubiblock0_0`.
- `ubi1` s’enganxa a `mtd48`, nom `user_data`. El log diu 441 MiB, que és la mida arrodonida.
- Dins `user_data` hi ha els volums `customer`, `data` i `xlog`.

`/etc/setup_link.sh` crea els enllaços `boot`, `rootfs`, `lk` i la resta a partir de `bootslot=` de la línia de comandes. El slot actiu d’aquelles arrencades era el A. El slot actual s’ha de tornar a llegir.

## Mides de sistema de fitxers

Les mides que surten al syslog per a `nvcfg`, `nvdata`, `protect` o `/rom` són mides del sistema de fitxers muntat. No són la capacitat de la partició MTD. La taula de dalt és la que s’ha de fer servir com a capacitat.
