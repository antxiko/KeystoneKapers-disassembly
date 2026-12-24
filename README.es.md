# Keystone Kapers - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Keystone Kapers** (Activision / Pony Canyon, 1984) para MSX, un cartucho de 16 KB que se pone en el sitio de la BIOS.

- **100 %** del binario explicado: 5.590 bytes de código y 10.794 de datos con nombre; ni un byte sin asignar.
- **52,2 %** de las instrucciones comentadas, 332 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- El edificio entero, con los estorbos de cada nivel: [EL EDIFICIO](docs/es/EL-EDIFICIO.md). Todos los estorbos, jugados: [LOS ESTORBOS](docs/es/LOS-ESTORBOS.md).
- Las dos trampas para las copias, el ladrón que no se deja acorralar y otros hallazgos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un Z80 escrito en Python.

La web: <https://antxiko.github.io/KeystoneKapers-disassembly/es/>
(en inglés: <https://antxiko.github.io/KeystoneKapers-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `keystonekapers.rom` (sha1 `fb4724b8...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
