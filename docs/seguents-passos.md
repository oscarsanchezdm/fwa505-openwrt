# Què cal per continuar

**Encara no s’ha de gravar res.**

## A la unitat, amb la carcassa oberta

1. Connectar la UART de `J28` amb un adaptador del nivell lògic de la placa, sense alimentar la placa des de l’adaptador.
2. Capturar el log d’arrencada complet, inclosa la part del LK.
3. Si hi ha una shell, llegir `/proc/mtd`, `/proc/cmdline` i el slot actiu.
4. Copiar les particions a un USB i comprovar que cada còpia es pot tornar a llegir.
5. Comparar la taula llegida amb [particions.md](particions.md).

La llista de material prevista és un adaptador USB-UART del nivell correcte, cables, un multímetre, un USB de 16 GB en FAT32, eines de plàstic i el paquet oficial 1.71 desat a part.

## Fora de la unitat

- Mantenir el mapa de particions com a hipòtesi de treball fins a la confirmació.
- No preparar una imatge per gravar mentre no se sàpiga si el LK accepta un rootfs nou.
- Si més endavant es compila alguna cosa, el primer límit de mida és el rootfs: 64 MiB de partició, i 33013760 bytes si es conserva el volum UBI de fàbrica.
- Conservar el kernel 4.19.205, el DTB del FWA505, el firmware del mòdem i `mt_wifi` en qualsevol primera prova.
- No fer servir imatges del NR5103, de la DWR-2000M ni d’altres plaques MT6890.

## Claus

Per compilar un kernel o un rootfs no cal la frase de pas de l’embolcall oficial ni cap clau privada. Aquestes dades serveixen per obrir o per signar paquets, i no es publiquen aquí.

La clau pública del firmware es pot tornar a treure del paquet oficial o del GPL. La frase de pas de cada paquet oficial es pot tornar a obtenir del mateix paquet quan calgui obrir-lo. Les còpies de treball es queden fora d’aquest repositori.
