# El sonido

Los MP3 salen de ejecutar las rutinas de sonido del cartucho y sintetizar lo que escriben en el chip (`tools/sonidos.py`): no están grabados de un MSX.

| Las músicas | |
|---|---|
| El título (0x321A) | <audio controls src="../audio/musica_titulo.mp3"></audio> |
| Ladrón atrapado (0x323F) | <audio controls src="../audio/musica_atrapado.mp3"></audio> |
| Una vida menos (0x3176) | <audio controls src="../audio/musica_vida_perdida.mp3"></audio> |

| Los efectos | |
|---|---|
| Los pasos (0x3118) | <audio controls src="../audio/pasos.mp3"></audio> |
| El salto (0x3344) | <audio controls src="../audio/salto.mp3"></audio> |
| Un maletín o una bolsa (0x3122) | <audio controls src="../audio/botin.mp3"></audio> |
| Un golpe (0x3145) | <audio controls src="../audio/golpe.mp3"></audio> |
| El ascensor llega (0x3366) | <audio controls src="../audio/campanilla.mp3"></audio> |
| La cuenta del tiempo que sobra, con la misma campanilla | <audio controls src="../audio/cuenta_del_tiempo.mp3"></audio> |

## La música del título no existe

Son **las otras dos, una detrás de otra**. En la ROM, las notas de perder una vida y las de atrapar al ladrón están seguidas. La del título empieza en las primeras, y como ahí no hay marca de final, sigue con las segundas.
