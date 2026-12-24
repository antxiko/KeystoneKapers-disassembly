#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Keystone Kapers'
EDITOR = 'Activision'
ANIO = 1984
REPOSITORIO = 'https://github.com/antxiko/KeystoneKapers-disassembly'
SHA1 = 'fb4724b8159beae132f89f394f71ce3934a61ae2'
TAM = 16384
CODIGO = 5590
DATOS = 10794
RUTINAS = 332
INSTRUCCIONES = 2688
COMENTARIOS = 1404


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Keystone Kapers</em> es un juego de Activision de 1984 para MSX. Todos los derechos sobre el juego siguen siendo de '
       'sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Keystone Kapers</em> is a 1984 Activision game for the MSX. All rights in the game remain with their holders. This '
       'is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Keystone Kapers - desensamblado comentado',
        'claim': 'Un polic&iacute;a, un ladr&oacute;n y unos grandes almacenes de tres plantas y azotea. Aqu&iacute; est&aacute; '
                 'el <b>edificio entero</b>, nivel a nivel, con cada estorbo jugado y las reglas que sigue el ladr&oacute;n. Y '
                 'sus secretos: <b>dos trampas para quien lo copie</b>, un ladr&oacute;n que hace trampa cuando lo acorralan y '
                 'un reparto del bot&iacute;n que es siempre el mismo.',
        'ficha': ['Activision - <b>(c) 1983, 1984</b>',
                  'por <b>Garry Kitchen</b>',
                  'en Jap&oacute;n, <b>Pony Canyon</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>fb4724b8...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un Z80 escrito en Python, y las partidas est&aacute;n jugadas con las teclas.'},
 'en': {'titulo': 'Keystone Kapers - commented disassembly',
        'claim': 'A policeman, a robber and a department store with three floors and a roof. Here is the <b>whole building</b>, '
                 'level by level, with every hazard played and the rules the robber follows. And its secrets: <b>two traps for '
                 'whoever copies it</b>, a robber who cheats when cornered and loot that is always laid out the same way.',
        'ficha': ['Activision - <b>(c) 1983, 1984</b>',
                  'by <b>Garry Kitchen</b>',
                  'in Japan, <b>Pony Canyon</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>fb4724b8...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on a Z80 written in Python, and the games are played with the keys.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the chase, the lift, the escalators and the points',
   'la persecuci&oacute;n, el ascensor, las escaleras y los puntos'),
  ('THE-BUILDING.html',
   'EL-EDIFICIO.html',
   'The building',
   'El edificio',
   'the eight screens in a row, and what is on them at each level',
   'las ocho pantallas seguidas, y lo que hay en cada nivel'),
  ('THE-HAZARDS.html',
   'LOS-ESTORBOS.html',
   'The hazards',
   'Los estorbos',
   'radios, trolleys, balls and planes, one by one',
   'radios, carritos, pelotas y avionetas, uno a uno'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the policeman, the robber and the rest',
   'el polic&iacute;a, el ladr&oacute;n y lo dem&aacute;s'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'three tunes and six effects, in MP3',
   'tres m&uacute;sicas y seis efectos, en MP3')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the two traps, the cheating robber and the initials',
   'las dos trampas, el ladr&oacute;n tramposo y las iniciales')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'a cartridge without the BIOS, the objects and the memory',
   'un cartucho sin BIOS, los objetos y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'titulo.png'
