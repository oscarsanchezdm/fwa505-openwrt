# Estat i límits

Tot el que hi ha aquí és anàlisi. **No s’ha provat cap arrencada d’una imatge pròpia.**

## El que ja es pot dir

El FWA505 estudiat porta un sistema de fabricant basat en OpenWrt 19.07-SNAPSHOT, amb kernel Linux 4.19.205, GCC 7.5.0 d’OpenWrt i musl. El target declarat és `mt6890/evb6890v1_64_cpe_nand`. La compilació del kernel és del 12 d’agost de 2026.

OpenWrt oficial no té un target `mt6890`. A la línia 25.12, els targets MediaTek publicats són `filogic`, `mt7622`, `mt7623` i `mt7629`. El kernel principal no té suport de placa per al MT6890.

El camí realista, mentre es conservi el kernel de fabricant, és mantenir el kernel 4.19.205, el DTB del FWA505 i el firmware i els mòduls del mòdem i del Wi-Fi. Un espai d’usuari més nou només té sentit si és compatible amb aquest kernel. La línia 24.10 és el sostre que s’ha vist en una altra placa MT6890, la D-Link DWR-2000M. Això no s’ha demostrat en aquest FWA505.

El kernel de fàbrica té `CONFIG_TUN=y` i no té WireGuard (`CONFIG_WIREGUARD` no està activat). `iptables` hi és com a mòdul. `nf_tables` no hi és. Els mòduls porten `modversions` i vermagic `4.19.205 SMP mod_unload modversions aarch64`. No hi ha signatura de mòduls.

Al firmware de fàbrica, `opkg` hi és, però els feeds apunten a `downloads.openwrt.org` per a `19.07-SNAPSHOT` i el target `mt6890`, i aquesta ruta retorna 404. L’accés SSH d’administració entra a ZySH, no a una shell. L’overlay és a la RAM. Amb aquest firmware no es pot instal·lar el mòdul de WireGuard.

## El que encara no està demostrat

- Que el mapa de particions del log coincideixi amb `/proc/mtd` el dia de la prova.
- Quin slot està actiu ara. Els logs del 29 de juny i del 2 de juliol de 2026 van arrencar el slot A.
- Si el LK d’aquesta unitat rebutja un boot o un rootfs que no portin la signatura original. El binari del LK conté la verificació, i els logs que tenim comencen quan el kernel ja ha arrencat.
- Que una imatge híbrida arrenqui, tingui xarxa, Wi-Fi o mòdem.
- Que es pugui tornar al firmware oficial després d’una prova fallida. La recuperació depèn de conservar el preloader, el LK i les particions d’identitat.

## Criteri abans de gravar

1. Confirmar `/proc/mtd`, `/proc/cmdline` i el slot actiu.
2. Copiar les particions i comprovar que la còpia es pot llegir.
3. No tocar `preloader`, `lk` ni `tee` en la primera prova.
4. Deixar el slot en marxa intacte i escriure només el slot inactiu, si la prova arriba a fer-se.
