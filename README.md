# FWA505 i OpenWrt

Notes de treball per estudiar si un Zyxel Nebula FWA505 de primera generació pot arrencar una imatge propera a OpenWrt.

**Res d’això s’ha provat a la unitat.** No s’ha gravat cap imatge, no s’ha obtingut una shell root i no s’ha capturat encara la consola UART. Les mides de partició surten del log d’arrencada d’aquesta unitat i es faran servir com a mapa de treball. Abans de qualsevol escriptura cal confirmar-les a la unitat i fer una còpia de les particions.

Aquest repositori és públic. No hi ha logs de la unitat, números de sèrie, MAC, identificadors de la SIM, hashes de contrasenya, frases de pas ni claus privades.

## Estat

| Tema | Estat |
| --- | --- |
| Model | FWA505 de primera generació, firmware `V1.71(ACKO.0)C0` |
| Sistema de fàbrica | OpenWrt de fabricant `19.07-SNAPSHOT`, kernel `4.19.205` |
| Mapa de particions | Llegit del log d’arrencada; pendent de confirmar amb `/proc/mtd` |
| Imatge OpenWrt pròpia | No compilada |
| Arrencada d’una imatge pròpia | No provada |
| WireGuard al firmware de fàbrica | El kernel no porta el mòdul |

## Documents

- [Estat i límits](docs/estat.md)
- [Maquinari observat](docs/maquinari.md)
- [Particions](docs/particions.md)
- [Firmware oficial 1.71](docs/firmware.md)
- [Què cal per continuar](docs/seguents-passos.md)
- [Què no es publica](docs/privacitat.md)

## Fonts

Les notes surten de tres fonts, i cada document diu quina fa servir:

1. El paquet oficial `Nebula FWA505_1.71(ACKO.0)C0`, SHA-256 `23a604dccd4a34548adf2cc72668b82522a6a0b8b21a7dfb71e78ceec0e8620a`.
2. El codi GPL publicat per al NR5103 `V4.19(ABYC.6)C0`, SHA-256 `da8779e74e052226aadf5feefb3199c1ccf23327e361d3ec2d0d298b4c47bc6a`. Aquest arbre és d’un model germà, amb kernel `4.19.190`. No és un arbre del FWA505.
3. Logs d’arrencada de la unitat estudiada. Els logs originals no es publiquen.

El NR5103 i altres plaques MT6890 només serveixen com a hipòtesi. Una imatge d’un altre model no s’ha de gravar en aquest FWA505.
