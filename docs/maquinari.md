# Maquinari observat

Dades del FWA505 de primera generació estudiat i del firmware 1.71. **La consola UART encara no s’ha obert en una sessió de treball.**

## Plataforma

- SoC: MediaTek MT6890, 4 nuclis Cortex-A55, `aarch64`.
- Emmagatzematge: NAND. El log d’arrencada mostra pàgina de 4 KiB, bloc d’esborrat de 256 KiB i OOB de 64 bytes.
- Mòdem: Quectel RG500L-EU, amb CCCI. La versió de firmware del mòdul vista a la unitat és `RG500LEUACR04A02M8G_OCPU_50.001.50.001`.
- Wi-Fi: MediaTek MT7915, amb el mòdul de fabricant `mt_wifi`.
- RAM visible al sistema en marxa: `MemTotal` 646616 kB, i swap de 208892 kB.
- El DTB del firmware 1.71 declara el model `MediaTek evb6890v1_64_cpe_nand` i el compatible `mediatek,mt6890`. Hi ha més d’un node de memòria, amb mides `0x3e605000` i `0x1e800000`. La RAM que veu el sistema en marxa és més gran que `0x1e800000`, així que el mapa final el deu ajustar el carregador. Això encara no s’ha mesurat per UART.

## Arrencada

El DTB porta aquesta línia de consola: `console=ttyS0,921600n1`. També porta `ubi.mtd=28` com a valor compilat. Als logs, el kernel ha muntat `rootfs_a` des de `mtd29`. El LK del firmware 1.71 conté les cadenes `bootslot=a` amb `ubi.mtd=29` i `bootslot=b` amb `ubi.mtd=42`. El valor del DTB no és el que fa servir la unitat quan arrenca el slot A.

El banner del firmware encara diu `Product: NR5103`. La capçalera del paquet oficial porta `boardId` `NR5103`, `chipId` `mt6890` i `modelId` `05 01 00 05`. El nom comercial de la unitat és FWA505.

## UART

A la placa hi ha el connector `J28`, de 4 pins. Les fotos mostren sérigrafia al costat del connector. L’ordre exacte dels pins, el nivell de tensió i si TX i RX estan creuats **no s’han confirmat amb un adaptador**. Fins que no hi hagi una captura, no es dona el pinout per bo.

La consola del DTB és a 921600 8N1. Qualsevol adaptador ha de ser del mateix nivell lògic que la placa. No s’ha de connectar l’alimentació de l’adaptador al pin d’alimentació del connector.

## Accés actual

L’accés d’administració per SSH entra a ZySH. Les ordres disponibles són les del menú de ZySH. `cat`, `uname` i una shell no hi són. Això no permet llegir `/proc/mtd` ni fer la còpia de les particions.
