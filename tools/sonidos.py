#!/usr/bin/env python3
"""Los sonidos de Keystone Kapers, sacados ejecutando su propio motor: 0x1875 (callar), 0x188B (pedir el sonido B) y
0x18B1, una vez por cuadro, como en 0x08C1. Lo que escribe en el PSG va a tools/psg_sintesis.py.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# fichero: [(cuadro, sonido)], tal como los pide el juego
JUNTOS = {
    "musica_titulo": [(0, 16), (0, 17), (0, 18)],                      # 0x17E5, 0x17EB, 0x17F1
    "musica_atrapado": [(0, 10), (0, 11), (0, 12)],                    # 0x11B5, 0x11BB, 0x11C1
    "musica_vida_perdida": [(0, 7), (0, 8), (0, 9)],                   # 0x1202, 0x1208, 0x120E
    "pasos": [(8 * k, 2 + k % 2) for k in range(16)],                  # 0x0EE4 y 0x0EF0: fotogramas 0 y 8
    "botin": [(0, 4), (0, 5)],                                         # 0x10C8, 0x10CE
    "golpe": [(0, 6)],                                                 # 0x111B
    "salto": [(0, 13)],                                                # 0x0DD2
    "campanilla": [(0, 15)],                                           # 0x0286
    "cuenta_del_tiempo": [(4 * k, 15) for k in range(20)],             # 0x164B: uno cada cuatro cuadros
}
SUELTOS = range(1, 19)
CANALES = (0xE00D, 0xE017, 0xE021, 0xE02B)


def captura(pedidos):
    """Las escrituras al PSG, cuadro a cuadro, hasta que los cuatro canales se paran."""
    from cartucho_run import Cartucho
    g = Cartucho()

    def llama(d):
        g.sp = 0xF000
        g._push(0xFFF0)
        g.pc = d
        while g.pc != 0xFFF0:
            g.paso()
    llama(0x1875)
    out, pedidos = [], sorted(pedidos)
    while True:
        while pedidos and pedidos[0][0] == len(out):
            g.b = pedidos.pop(0)[1]
            llama(0x188B)
        g.psg_escr = []
        llama(0x18B1)
        out.append(g.psg_escr)
        if not pedidos and all(g.mem[c] == 0xFF for c in CANALES):
            return out
        assert len(out) < 2000


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for n, p in JUNTOS.items():
        c = captura(p)
        assert not ps.sonido_mudo(c), n
        ps.a_mp3(ps.sintetiza(c + [[]] * 12, 60, {7: 0xBF}), os.path.join(carpeta, n + ".mp3"))
        print(n, len(c), "cuadros, %.2f s" % (len(c) / 60))


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "work/web")
