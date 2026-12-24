#!/usr/bin/env python3
"""Las pantallas de Keystone Kapers montadas desde la ROM: la VRAM que tendria el MSX, escrita por codigo propio que
transcribe las rutinas del cartucho. No ejecuta nada. tests/test_juego.py las compara punto a punto con el cartucho."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

ROM = F.ROM
SPR_MARCA, SPR_RADAR = 20, 24


class Pantalla:
    def __init__(self):
        self.v = bytearray(0x4000)
        self.regs = bytearray([0x00, 0xE2, 0x06, 0x80, 0x00, 0x36, 0x07, 0x01])

    def pon(self, d, datos):
        self.v[d:d + len(datos)] = bytes(datos)

    def suelta(self, d, a, n):
        self.pon(d, F.desempaqueta(a, n))

    def sprite(self, k, y, x, dibujo, color):
        self.pon(0x1B00 + 4 * k, [y & 0xFF, x & 0xFF, dibujo, color])

    def imagen(self, escala=1):
        import vdp
        return vdp.imagen(bytes(self.v), bytes(self.regs), escala)


def _comun():
    """0x00C0-0x00F2"""
    p = Pantalla()
    p.pon(0x1800, b"\x20" * 0x300)
    p.pon(0x1B00, b"\xd0")
    p.pon(0x0100, ROM[0x2EF8:0x30C8])
    return p


def titulo(brillo=0):
    """0x17AF; `brillo` es la posicion (0 a 3) de la fila de colores de 0x184F."""
    p = _comun()
    p.suelta(0x1800, 0x2D95, 0x143)
    p.pon(0x2000, ROM[0x2ED8:0x2EF8])
    p.suelta(0x0000, 0x2C40, 0x20)
    p.suelta(0x0300, 0x2C61, 0x134)
    p.pon(0x2000, ROM[0x184F + brillo:0x1853 + brillo])
    return p


def base():
    """0x09F5"""
    p = _comun()
    p.suelta(0x0000, 0x2921, 0x51)
    p.suelta(0x01F8, 0x2973, 0x2CC)
    p.pon(0x2000, ROM[0x223C:0x225C])
    p.suelta(0x1800, 0x225D, 0x13D)
    p.pon(0x1B00, b"\xe0" * 0x100)
    p.suelta(0x3B00, 0x1C1E, 0x338)
    p.suelta(0x3800, 0x1F57, 0x171)
    p.suelta(0x3300, 0x1C1E, 0x338)
    p.suelta(0x3000, 0x20C9, 0x173)
    return p


def fondo(n):
    p = base()
    p.pon(0x1840, F.pantalla(n))
    return p


# ---------------------------------------------------------------------------- objetos
def objeto(n, sprite=0):
    """0x150A: un objeto recien creado con la plantilla n: las 11 casillas."""
    return bytearray(F.plantilla(n)) + bytearray([sprite, 0, 0])


def dibuja(p, o, k=None):
    """0x13C2: pinta el objeto con el fotograma k (el que le toca, si no se dice)."""
    a = o[2] | o[3] << 8
    t = o[0] & 0x3F
    if not a:
        return 0
    ancho, _, piezas = F.forma(a)
    cuadros = F.fotogramas(t).get(o[6])
    if not cuadros:
        return 0
    f = cuadros[o[9] if k is None else k]
    if o[0] & 0x80:
        oculto = o[0] in (0x82, 0x84) and (o[4] > 0xF6 - ancho or o[4] <= 7 + ancho)
        for q, (dx, dy, color) in enumerate(piezas):
            x, bit = (o[4] + 32, 0x80) if o[4] < 9 else (o[4], 0)      # 0x143E-0x144B
            p.sprite(o[8] + q, 0xE0 if oculto else o[5] + dy, x + dx, f[q], color | bit)
    else:
        c = 0x1800 + (o[5] & 0xF8) * 4 + (o[4] >> 3)
        for q, d in enumerate(piezas):
            p.v[c + d] = f[q]
    return len(cuadros)


def avanza(o):
    """0x1386"""
    m = F.pasos(o[7])
    if m:
        dx, dy = m[o[10]]
        o[4], o[5] = o[4] + dx & 0xFF, o[5] + dy & 0xFF
        o[10] = (o[10] + 1) % len(m)


class Estorbos:
    """Los de una pantalla: 0x0BDC los coloca y 0x1024 los mueve cuadro a cuadro."""

    def __init__(self, nivel, pantalla, derecha=False, plano=None, libre=None):
        clases = F.clase_por_nivel(max(nivel, 1))[-1] if nivel else [2] * 4
        tabla = [2] + clases + [4, 3, 5, 6]                            # 0xE19F
        plano = plano or F.mapa()
        self.o, self.pantalla, self.pelotas = [], pantalla, 20
        for planta in range(4):
            c = plano[planta][pantalla]
            n = 0 if libre == planta and c < 7 else c
            q = tabla[n]
            for b in (3, 2, 1):
                o = objeto(q, 4 + 2 * planta + b)
                o[5] = o[5] + 0x32 + 8 * (12 - 4 * planta) & 0xFF
                t = o[0] & 0x3F
                if t == 3:
                    o[6] |= planta == 3
                elif t < 6 and not derecha:
                    o[7] |= 1
                    o[6] |= 1
                    o[4] = -o[4] & 0xFF
                self.o.append(o)
                q = q + 1 if o[1] & 0x10 else 2

    def cuadro(self, p, fase):
        self.pelotas -= 1
        for k, o in enumerate(self.o):
            t = o[0] & 0x3F
            if t in (6, 7):
                self._pinta(p, o)
            elif t == 3:
                if fase & 3 == 3 - k % 3:
                    self._pinta(p, o)
            elif t in (8, 9):
                if fase == 1:
                    self._pinta(p, o)
            elif t:
                if t == 2 and not self.pelotas:
                    o[7] = (o[7] & 0xF8) + (o[7] + 2 & 7)
                    o[10] = 0
                avanza(o)
                self._pinta(p, o)
        if not self.pelotas:
            self.pelotas = 20

    @staticmethod
    def _pinta(p, o):
        n = dibuja(p, o)
        if n:
            o[9] = (o[9] + 1) % n


# ---------------------------------------------------------------------------- lo demas de la pantalla
def suelo(p, n):
    """0x095A: los sprites que completan el suelo junto a las escaleras."""
    p.pon(0x1B70, b"\xe0" * 16)
    if n == 0:
        p.pon(0x1B70, ROM[0x089D:0x08A5])
    elif n == 7:
        p.pon(0x1B70, ROM[0x08A5:0x08A9])


def pie(p, copyright=False):
    """0x181F y 0x1837"""
    if copyright:
        p.pon(0x1B50, b"\xe0" * 16)
        p.pon(0x1AED, ROM[0x08B0:0x08B7])
    else:
        p.pon(0x1B50, ROM[0x088D:0x089D])
        p.pon(0x1AED, ROM[0x08A9:0x08B0])


def marcador(p, vidas=3, tiempo=50, puntos=0, tinta=14):
    """0x1718 y 0x1795"""
    p.pon(0x1804, [0x5F] * 3)
    p.pon(0x1804, [0x3F] * vidas)
    p.pon(0x180F, [0x5F if c == " " else ord(c) for c in "%2d" % tiempo])
    p.pon(0x1816, [0x5F if c == " " else ord(c) for c in "%6d" % puntos])
    p.pon(0x2006, [tinta << 4 | 1] * 2)


def _punto(y, menos, x, pantalla):
    """0x12B5"""
    return (0x96 + (((y - menos & 0xFF) >> 2) * 5 >> 3), min(0x40 + 15 * pantalla + (x >> 4), 0xB7))


def radar(p, kelly, ladron, ascensor):
    """0x126D. kelly y ladron = (X, Y, pantalla); kelly None si va en el ascensor; ascensor = su Y."""
    for k, q in enumerate((kelly, ladron, (0x7C, ascensor, 3))):
        dib, col = ROM[0x0878 + 4 * k], ROM[0x0879 + 4 * k]
        if q is None:
            p.sprite(24, 0xE0, 0xE0, dib, col)
            continue
        y, x = _punto(q[1], (10, 0, 5)[k], q[0] + (8 if k == 0 else 0) & 0xFF, q[2])
        p.sprite(24 + k, y, x, dib, col)


def kelly(x, planta=0, derecha=False, postura=0, k=0, agachado=False):
    """El objeto de Kelly en su sitio."""
    o = objeto(0, 16)
    o[1] = int(derecha)
    o[4], o[5], o[6], o[9] = x, 0x8C - 32 * planta & 0xFF, postura, k
    if agachado:
        o[2], o[3], o[5], o[6] = 0x31, 0x04, o[5] + 2, 0x10
    return o


def ladron(x, planta=1, derecha=True, k=0):
    o = objeto(1, 0)
    o[4], o[5], o[6], o[9] = x, 0x66 + 32 - 32 * planta & 0xFF, 2 | derecha, k
    return o


def escena(nivel, n, derecha=False, cuadros=40, quien=None, malo=None, plano=None, ascensor=None, **m):
    """Una pantalla del edificio con los estorbos de un nivel tras `cuadros` cuadros."""
    p = fondo(n)
    p.regs[6] = 6 if derecha else 7
    e = Estorbos(nivel, n, derecha, plano)
    for c in range(cuadros):
        e.cuadro(p, c % 4 + 1)
    suelo(p, n)
    pie(p)
    marcador(p, **m)
    if n == 3 and ascensor is not None:
        o = objeto(23)
        o[5] = 0x69 + 32 - 32 * ascensor
        dibuja(p, o, 2)
    if quien is not None:
        dibuja(p, quien)
    if malo is not None:
        dibuja(p, malo)
    return p
