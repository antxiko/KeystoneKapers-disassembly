#!/usr/bin/env python3
"""Las pantallas dibujadas desde la ROM (tools/pinta.py) contra el cartucho en marcha, punto a punto.

Kelly va "dentro del ascensor" (bit 5 de 0xE036) para que nada choque con el, y el ladron esta en otra pantalla. El nivel y
la pantalla se ponen en la memoria: es una comprobacion, no una partida.

Uso: coteja.py [nivel ...]"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402
import vdp  # noqa: E402
from cartucho_run import Cartucho  # noqa: E402

BUCLE = 0x0199


def distintos(p, g, sat=True):
    """Puntos distintos entre la pantalla p y el cartucho; los sprites, los de su copia en RAM, que ya es la del cuadro."""
    v = bytearray(g.vdp.vram)
    if sat:
        v[0x1B00:0x1B80] = g.mem[0xE0E4:0xE164]
    a, b = vdp.tela(bytes(p.v), bytes(p.regs)), vdp.tela(bytes(v), bytes(g.vdp.regs))
    return sum(x != y for f, h in zip(a, b) for x, y in zip(f, h))


def en_marcha():
    g = Cartucho()
    g.hasta(0x013C)
    g.mem[0xE0DC:0xE0DE] = b"\x01\x00"                                 # el titulo, un cuadro
    g.hasta(BUCLE)
    return g


def pon_nivel(g, nivel):
    m = g.mem
    m[0xE16A] = nivel - 1
    m[0xE1A0:0xE1A4] = bytes(F.clase_por_nivel(nivel)[-1])


def entra(g, n, derecha):
    """Kelly entra en la pantalla n."""
    m = g.mem
    m[0xE166], m[0xE168], m[0xE1A9], m[0xE178] = n, (n + 4) % 8, 0x50, 0
    m[0xE1B4] = 0xFF                                                   # que repinte el marcador
    m[0xE1C3], m[0xE1C2] = 1, 0x80
    m[0xE039], m[0xE03A], m[0xE172] = 0xE0, 0x8C, 0                    # lejos de las escaleras
    m[0xE044], m[0xE045], m[0xE171] = 0x80, 0x66, 1
    m[0xE036], m[0xE17F:0xE19F] = 0x20 | derecha, F.ROM[0x0846:0x0866]
    if m[0xE167] == n:
        m[0xE167] = n ^ 1
    g.vdp.regs[6] = 6 if derecha else 7
    for k in range(16, 19):
        m[0xE0E4 + 4 * k] = 0xE0
    g.hasta(0x0175)
    g.hasta(BUCLE)


def compara(g, nivel, n, derecha, marcas=(1, 12, 47)):
    entra(g, n, derecha)
    e, p, out = P.Estorbos(nivel, n, bool(derecha)), P.fondo(n), []
    p.regs[6] = 6 if derecha else 7
    P.suelo(p, n)
    P.pie(p)
    for c in range(1, max(marcas) + 1):
        g.paso()
        g.hasta(BUCLE)
        e.cuadro(p, (c - 1) % 4 + 1)
        if c in marcas:
            for q in (24, 25, 26):                                     # el radar va aparte
                p.v[0x1B00 + 4 * q] = g.mem[0xE0E4 + 4 * q] = 0xE0
            P.marcador(p, 3, int("%x" % g.mem[0xE1A9]), 0)
            out.append(distintos(p, g))
    return out


def main():
    niveles = [int(x) for x in sys.argv[1:]] or range(1, 17)
    g, malas, hechas = en_marcha(), 0, 0
    for nivel in niveles:
        pon_nivel(g, nivel)
        r = {}
        for n in range(8):
            d = compara(g, nivel, n, (n + nivel) & 1)
            hechas += len(d)
            malas += sum(x > 0 for x in d)
            r[n] = d
        print("nivel", nivel, r if any(any(d) for d in r.values()) else "0 puntos distintos en las 8 pantallas", flush=True)
    print("%d fotos, %d con algun punto distinto" % (hechas, malas))
    return malas


if __name__ == "__main__":
    sys.exit(1 if main() else 0)
