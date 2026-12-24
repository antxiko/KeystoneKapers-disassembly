#!/usr/bin/env python3
"""Los GIF: el cartucho ejecutado y jugado con las teclas (tools/partida.py). Donde se cambia algo en la memoria para que
una escena salga antes, lo dice la descripcion de la escena, y tambien work/INFORME-WEB.md.

Uso: escenas.py <carpeta> [escena ...]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from partida import KELLY, LADRON, Partida  # noqa: E402
from cartucho_run import Cartucho  # noqa: E402
import vdp  # noqa: E402

CADA = 3                                    # un fotograma cada tres cuadros: 20 por segundo


class Camara:
    def __init__(self):
        self.t, self.n = [], 0

    def __call__(self, g):
        """Mientras el cartucho pinta una pantalla nueva (0x0175-0x0199) se repite el fotograma anterior."""
        if self.n % CADA == 0 and self.t and g.pintando:
            self.t.append(self.t[-1])
        elif self.n % CADA == 0:
            self.t.append((bytes(g.vdp.vram[0x0000:0x4000]), bytes(g.vdp.regs)))
        self.n += 1

    def guarda(self, ruta, ultimos=None):
        v = self.t[-(ultimos // CADA):] if ultimos else self.t
        gf = vdp.Gif()
        for vram, regs in v:
            gf.pon(vdp.imagen(vram, regs, 1), CADA)
        gf.guarda(ruta)
        print(os.path.basename(ruta), "%.1f s," % (len(v) * CADA / 60), len(gf), "imagenes,",
              os.path.getsize(ruta) // 1024, "KB", flush=True)


def coloca(g, planta, pantalla, x, lado):
    """Pone a Kelly en otra planta y pantalla (0xE172, 0xE166, X, Y y hacia donde mira)."""
    m = g.mem
    m[0xE172], m[0xE166], m[KELLY + 4], m[KELLY + 5] = planta, pantalla, x, 0x8C - 32 * planta
    m[KELLY + 1] = lado == "der"
    g.vdp.regs[6] = 6 if lado == "der" else 7
    g.lado = lado


def coloca_ladron(g, planta, pantalla, x):
    m = g.mem
    m[0xE171], m[0xE168], m[LADRON + 4], m[LADRON + 5] = planta, pantalla, x, 0x86 - 32 * planta


def situa(g, planta, pantalla, x, lado, ladron=None):
    """Lo mismo, pero deja la pantalla ya pintada antes de empezar a grabar."""
    coloca(g, planta, pantalla, x, lado)
    if ladron:
        coloca_ladron(g, *ladron)
    if g.pantalla() != pantalla:
        g.hasta(0x0175)
        g.hasta(0x0199)
    coloca(g, planta, pantalla, x, lado)                               # la escalera de la 7 lo ha podido coger
    if ladron:
        coloca_ladron(g, *ladron)


def sonado(g, k, n=1):
    return sum(s == k for _, s in g.sonidos) >= n


def juega(g, cam, hasta, tope=6000, **k):
    for n in range(tope):
        g.cuadro_jugado(cam, **k)
        if hasta(g):
            return n
    raise RuntimeError("no llega")


def teclas(g, cam, n, *t):
    g.pulsa(*t)
    g.cuadros(n, cam)


def partida(d):
    """El nivel 1 desde el principio hasta subir la primera escalera, con las teclas y sin tocar nada."""
    g, cam = Partida(1), Camara()
    juega(g, cam, lambda g: g.planta() == 1 and not g.estado() & 0x80)
    g.cuadros(60, cam)
    cam.guarda(d + "partida.gif")


def atrapado(d):
    """El final de esa misma partida: la persecucion, el ladron atrapado y la cuenta del tiempo. Sin tocar nada."""
    g, cam = Partida(1), Camara()
    juega(g, cam, lambda g: g.mem[0xE16A] == 1)
    g.pulsa()
    g.cuadros(4 * g.reloj() + 100, cam)
    cam.guarda(d + "atrapado.gif", 60 * 16)


def ascensor(d):
    """Kelly espera el ascensor en la planta baja, sube y sale. Kelly empieza en la pantalla 3 (memoria)."""
    g, cam = Partida(1), Camara()
    situa(g, 0, 3, 0x9A, "izq")
    g.pulsa("izq")
    while g.x() > 0x84:                                                # 0x04AC: hay que estar a 4 puntos del centro
        g.un_cuadro()
        cam(g)
    g.pulsa()
    while not (g.mem[0xE173] == 0 and g.mem[0xE0D0] & 1):
        g.un_cuadro()
        cam(g)
    teclas(g, cam, 12)
    teclas(g, cam, 12, "arriba")
    g.pulsa()
    assert g.estado() & 0x20
    while not (g.planta() == 1 and g.mem[0xE0D0] & 1):
        g.un_cuadro()
        cam(g)
    teclas(g, cam, 20)
    teclas(g, cam, 8, "abajo")
    teclas(g, cam, 40, "izq")
    cam.guarda(d + "ascensor.gif", 720)


def _escalera(d, planta, pantalla, x, lado, nombre):
    g, cam = Partida(1), Camara()
    situa(g, planta, pantalla, x, lado)
    juega(g, cam, lambda g: g.planta() == planta + 1 and not g.estado() & 0x80, lado=lado)
    juega(g, cam, lambda g: cam.n > 230)
    cam.guarda(d + nombre)


def escaleras(d):
    """Las dos escaleras, pisandolas y nada mas. Kelly puesto cerca (memoria)."""
    _escalera(d, 0, 0, 0xD0, "izq", "sube_izquierda.gif")
    _escalera(d, 1, 7, 0x30, "der", "sube_derecha.gif")


# nombre: nivel, planta, pantalla; los sitios donde el botin del primer reparto no quita el estorbo
ESTORBOS = {
    "pelota_nivel_1": (1, 0, 6), "pelota_nivel_5": (5, 0, 6), "pelota_nivel_9": (9, 0, 6), "pelota_nivel_13": (13, 0, 6),
    "radio_nivel_2": (2, 1, 4), "radio_nivel_6": (6, 1, 4), "radio_nivel_10": (10, 1, 4),
    "carrito_nivel_3": (3, 0, 5), "carrito_nivel_7": (7, 0, 5), "carrito_nivel_11": (11, 0, 5),
    "avioneta_nivel_4": (4, 1, 3), "avioneta_nivel_8": (8, 1, 3), "avioneta_nivel_12": (12, 1, 3),
    "avioneta_nivel_16": (16, 1, 3)}


def estorbos(d, cuales=None):
    """Cada estorbo, salvado con las teclas. El nivel y el sitio de Kelly se ponen en la memoria; el ladron, lejos."""
    for n in cuales or ESTORBOS:
        nivel, planta, pantalla = ESTORBOS[n]
        g, cam = Partida(nivel), Camara()
        lado = "der" if planta & 1 else "izq"
        situa(g, planta, pantalla, 0x0F if planta & 1 else 0xF1, lado, (2, 1, 0x80))
        try:
            juega(g, cam, lambda g: g.pantalla() != pantalla or sonado(g, 6) or sonado(g, 7), 900, lado=lado)
        except RuntimeError:
            pass
        ok = g.pantalla() != pantalla and not sonado(g, 6) and not sonado(g, 7)
        print("  ", n, "salvado" if ok else "NO SALVADO")
        cam.guarda(d + n + ".gif")


def da_la_vuelta(d):
    """Nivel 4: la avioneta que Kelly ha esquivado sale por la izquierda, entra por la derecha y le da al salir (X de ocho
    bits, 0x1397). Nivel y sitio, en la memoria; el ladron, lejos."""
    g, cam = Partida(4), Camara()
    situa(g, 1, 3, 0x0F, "der", (2, 1, 0x80))
    while not sonado(g, 7):
        x, a = g.x(), g.mem[0xE04B + 33 + 4]
        pasada = getattr(g, "pasada", False) or a < x - 12
        g.pasada = pasada
        g.pulsa("abajo" if x >= 0x50 and not pasada else "der")
        g.un_cuadro()
        cam(g)
        assert g.pantalla() == 3
    g.cuadros(60, cam)
    cam.guarda(d + "avioneta_da_la_vuelta.gif")


def golpe(d):
    """Nivel 1: Kelly se deja dar por la pelota y el tiempo baja nueve de golpe. Puesto en la pantalla 6 (memoria)."""
    g, cam = Partida(1), Camara()
    situa(g, 0, 6, 0xF1, "izq")
    g.pulsa("izq")
    while not sonado(g, 6):
        g.un_cuadro()
        cam(g)
    g.cuadros(100, cam)
    cam.guarda(d + "golpe.gif", 200)


def avionazo(d):
    """Nivel 4: la avioneta le da y cuesta una vida. Nivel y pantalla, en la memoria."""
    g, cam = Partida(4), Camara()
    situa(g, 1, 3, 0x0F, "der", (2, 1, 0x80))
    g.pulsa("der")
    while not sonado(g, 7):
        g.un_cuadro()
        cam(g)
    g.pulsa()
    g.cuadros(290, cam)
    cam.guarda(d + "vida_perdida.gif", 380)


def tiempo(d):
    """El tiempo se acaba (se pone a 5 en la memoria): los colores corren y se pierde una vida."""
    g, cam = Partida(1), Camara()
    g.mem[0xE1A9], g.mem[0xE1B4], g.mem[0xE178] = 0x05, 0xFF, 0
    while not sonado(g, 7):
        g.un_cuadro()
        cam(g)
    g.cuadros(260, cam)
    cam.guarda(d + "tiempo_agotado.gif", 600)


def se_escapa(d):
    """El ladron llega al final de la azotea y se va: una vida. Kelly y el ladron, puestos en la azotea (memoria)."""
    g, cam = Partida(1), Camara()
    situa(g, 3, 7, 0x20, "der", (3, 7, 0x98))
    g.mem[0xE178] = 0
    g.pulsa("der")
    while not sonado(g, 7):
        g.un_cuadro()
        cam(g)
    g.pulsa()
    g.cuadros(120, cam)
    cam.guarda(d + "se_escapa.gif")


def botin(d):
    """El maletin de la planta baja y la bolsa de la primera, con el reparto con el que empieza la partida."""
    for planta, pantalla, nombre in ((0, 4, "coge_maletin"), (1, 6, "coge_bolsa")):
        g, cam = Partida(1), Camara()
        lado = "der" if planta else "izq"
        situa(g, planta, pantalla, 0x30 if planta else 0xD0, lado)
        juega(g, cam, lambda g: sonado(g, 4), lado=lado)
        g.cuadros(45, cam)
        cam.guarda(d + nombre + ".gif")


def extremo(d):
    """0x098F: Kelly entra en la pantalla 0 con el ladron en ella y el cartucho lo planta en la planta de arriba."""
    g, cam = Partida(1), Camara()
    situa(g, 0, 1, 0x50, "izq", (0, 0, 0xB0))
    g.mem[0xE178] = 0
    g.pulsa("izq")
    while g.pantalla() != 0:
        coloca_ladron(g, 0, 0, 0xB0)
        g.un_cuadro()
        cam(g)
    g.cuadros(150, cam)
    cam.guarda(d + "ladron_arriba.gif")


def vida_extra(d):
    """9.950 puntos y dos vidas de reserva (memoria): el maletin hace los 10.000 y sale otro sombrero."""
    g, cam = Partida(1), Camara()
    situa(g, 0, 4, 0xD0, "izq")
    g.mem[0xE1AA:0xE1AD], g.mem[0xE1A8], g.mem[0xE1B4] = b"\x50\x99\x00", 2, 0xFF
    juega(g, cam, lambda g: sonado(g, 4), lado="izq")
    g.cuadros(60, cam)
    cam.guarda(d + "vida_extra.gif")


def marcador_lleno(d):
    """999.950 puntos (memoria) y un maletin: se queda en 999999, suena la musica de atrapar y se acaba la partida."""
    g, cam = Partida(1), Camara()
    situa(g, 0, 4, 0xD0, "izq")
    g.mem[0xE1AA:0xE1AD], g.mem[0xE1B4] = b"\x50\x99\x99", 0xFF
    juega(g, cam, lambda g: sonado(g, 10), lado="izq")
    g.cuadros(290, cam)
    cam.guarda(d + "marcador_lleno.gif")


def demostracion(d):
    """Sin vidas de reserva y sin tiempo (memoria): los 30 segundos de espera van sin grabar y despues Kelly anda solo."""
    g, cam = Partida(1), Camara()
    g.mem[0xE1A8], g.mem[0xE1A9], g.mem[0xE178] = 0, 0x01, 0
    while not g.mem[0xE179]:
        g.un_cuadro()
    g.hasta(0x016F)
    g.cuadros(60 * 20, cam)
    cam.guarda(d + "demostracion.gif")


def titulo(d):
    """El arranque: el titulo y el principio de la partida, sin tocar nada."""
    g, cam = Cartucho(), Camara()
    g.cuadros(300)
    g.cuadros(300, cam)
    cam.guarda(d + "arranque.gif")


TODAS = [titulo, partida, atrapado, ascensor, escaleras, estorbos, golpe, avionazo, tiempo, se_escapa, botin, extremo,
         vida_extra, marcador_lleno, demostracion]

if __name__ == "__main__":
    c = (sys.argv[1] if len(sys.argv) > 1 else "work/web").rstrip("/") + "/"
    os.makedirs(c, exist_ok=True)
    for f in TODAS:
        if len(sys.argv) < 3 or f.__name__ in sys.argv[2:]:
            f(c)
