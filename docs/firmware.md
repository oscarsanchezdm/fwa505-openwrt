# Firmware oficial 1.71

Paquet: `Nebula FWA505_1.71(ACKO.0)C0`. SHA-256 del zip: `23a604dccd4a34548adf2cc72668b82522a6a0b8b21a7dfb71e78ceec0e8620a`.

El fitxer interior és un embolcall `0RDH` xifrat. Un cop obert, el contingut és un tar amb les peces de sota. **Aquest repositori no publica el firmware, ni la frase de pas de l’embolcall, ni cap clau.**

La capçalera identifica el xip `mt6890` i encara porta el `boardId` `NR5103`. La versió és `V1.71(ACKO.0)C0`.

## Peces i partició de destinació

Totes aquestes peces caben a la partició corresponent del mapa de treball.

| peça | bytes | partició | capacitat |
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

L’script d’actualització escriu el preloader amb un desplaçament de 256 KiB. La imatge del preloader continua cabent a la partició de 4 MiB.

## Boot i rootfs

`boot-verified.img` és una imatge Android. El kernel comprimit ocupa 8083255 bytes. El DTB és al final de la imatge. El kernel descomprimit del firmware és Linux 4.19.205.

`ubi-rootfs.squashfs` és una imatge UBI de 132 blocs de 256 KiB. El volum 0 es diu `rootfs` i conté un squashfs xz de 32749582 bytes. La capacitat d’aquest volum és 33013760 bytes. Si es conserva aquest format, queden uns 258 KiB lliures. La partició de 64 MiB és més gran que la imatge UBI de 33 MiB. En marxa, el kernel veu els 64 MiB sencers.

El rootfs extret ocupa uns 133 MiB sense comprimir. L’overlay de fàbrica es munta a la RAM.

## Actualització A/B

L’script `/lib/upgrade/bootctrl.sh` del firmware 1.71 escriu el slot inactiu, copia al slot nou les peces que el paquet no porta, i després canvia la informació de slot. El slot que està en marxa es queda com estava.

Això descriu el comportament del firmware oficial. **No s’ha executat cap actualització pròpia.**

## Signatura

Els noms `*-verified` i el fitxer `root_ro.sig` encaixen amb el que diu el LK: el binari conté la càrrega verificada del boot i la verificació de signatura del rootfs. Els logs publicables d’aquesta unitat no mostren el resultat d’aquesta comprovació, perquè comencen a l’arrencada del kernel.

Una clau pública del rootfs de fàbrica coincideix amb la clau pública del target OpenWrt del GPL del NR5103. Aquesta clau serveix per comprovar. No serveix per signar una imatge nova.

## GPL del NR5103

El zip `V4.19(ABYC.6)C0` té SHA-256 `da8779e74e052226aadf5feefb3199c1ccf23327e361d3ec2d0d298b4c47bc6a`. És un SDK de plataforma, amb kernel 4.19.190 i target `evb6890v1_64_cpe`. El DTB NAND d’aquest arbre no és el DTB del FWA505. La taula de particions d’aquell GPL no coincideix amb el mapa d’aquesta unitat.

El GPL no es copia en aquest repositori. Tampoc s’hi copien les claus de signatura que hi pugui haver.
