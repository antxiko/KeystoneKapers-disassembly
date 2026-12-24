#!/usr/bin/env python3
"""Un jugador que sigue las reglas del listado, para grabar partidas de verdad con las teclas.

De donde sale cada regla:
  0x0E6C, 0x04BB   Kelly anda dos puntos por cuadro y cambia de pantalla en los bordes
  0x12E4           las escaleras cogen a Kelly con solo pisarlas: pantalla 0 (plantas baja y segunda) y 7 (primera)
  0x0F40           el ladron sube si Kelly esta por debajo; en la misma planta, huye de el
  0x1522, 0x155B   dos cosas se tocan si sus centros estan a la suma de sus medios anchos y altos, o menos
  0x04D3, 0x0510   el salto dura 30 cuadros; agachado, Kelly esta dos puntos mas abajo (0x0D06)
  0x1024           los estorbos se mueven antes que Kelly y se comprueban en cada cuadro
  0x19B5           una tecla cuenta cuando se ha leido dos veces igual: dos cuadros de retraso
Con eso calcula lo que va a pasar en los cuadros siguientes si anda, salta, se agacha o se para, y elige.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from cartucho_run import Cartucho  # noqa: E402

KELLY, LADRON = 0xE035, 0xE040
ESTORBOS = [0xE04B + 11 * k for k in range(12)]
RETRASO = 2


def tocan(x, y, ancho, alto, ox, oy, oa, ob):
    """0x1522, con sus cuentas de ocho bits."""
    c, e = alto + ob, ancho + oa
    if (c + oy & 0xFF) < y or (c + y & 0xFF) < oy:
        return False
    if not 0xFF - ox < e and (e + ox & 0xFF) < x:
        return False
    if not 0xFF - x < e and (e + x & 0xFF) < ox:
        return False
    return True


class Vuela:
    """Un estorbo, para adivinar donde estara."""
    def __init__(self, m, a):
        self.t, self.x, self.y, self.mov, self.paso = m[a] & 0x3F, m[a + 4], m[a + 5], m[a + 7], m[a + 10]
        self.ancho, self.alto, _ = F.forma(F.FORMA[self.t])

    def futuro(self, n, cuenta):
        x, y, mov, p, out = self.x, self.y, self.mov, self.paso, []
        for _ in range(n):
            cuenta -= 1
            if self.t == 2 and not cuenta:
                mov, p = (mov & 0xF8) + (mov + 2 & 7), 0
            if not cuenta:
                cuenta = 20
            if self.t in (2, 4, 5):
                m = F.pasos(mov)
                x, y, p = x + m[p][0] & 0xFF, y + m[p][1] & 0xFF, (p + 1) % len(m)
            se_ve = self.t == 5 or self.t == 3 or not (x > 0xF6 - self.ancho or x <= 7 + self.ancho)
            out.append((x, y, se_ve))
        return out


SALTO = [dy for _, dy in F.pasos(4)]
N = 100
ESPERAS = (1, 2, 3, 5, 8, 12, 16, 20, 24, 0)                         # lo mas tarde posible: el 0 es el ultimo


class Partida(Cartucho):
    def __init__(self, nivel=1, en_marcha=True, **k):
        """Pasa el titulo entero. `nivel` cambia el nivel (0xE16A) y los estorbos que tocan (0xE1A0-0xE1A3) justo cuando el
        cartucho los va a mirar (0x0BB0): es lo unico que se toca."""
        super().__init__(**k)
        self.sonidos, self.plan, self.cobros = [], [], 0
        self.nivel = nivel
        self.hasta(0x0BB0)
        if nivel > 1:
            self.mem[0xE16A] = nivel - 1
            self.mem[0xE1A0:0xE1A4] = bytes(F.clase_por_nivel(nivel)[-1])
        self.hasta(0x0199)

    def paso(self):
        if self.pc == 0x188B:                                          # `suena`: B es el sonido
            self.sonidos.append((self.cuadro, self.b))
        super().paso()

    # -------------------------------------------------- lo que se ve
    def x(self):
        return self.mem[KELLY + 4]

    def planta(self):
        return self.mem[0xE172]

    def pantalla(self):
        return self.mem[0xE167]

    def estado(self):
        return self.mem[KELLY + 1]

    def reloj(self):
        return int("%x" % self.mem[0xE1A9])

    def puntos(self):
        return int(bytes(self.mem[0xE1AA:0xE1AD])[::-1].hex())

    def vidas(self):
        return self.mem[0xE1A8]

    # -------------------------------------------------- pensar
    def _peligros(self):
        m, f = self.mem, self.planta()
        out = []
        for k in range(3):
            a = ESTORBOS[3 * f + k]
            if m[a] & 0x3F in (2, 3, 4, 5):
                out.append(Vuela(m, a).futuro(N, m[0xE17D]) + [Vuela(m, a)])
        return out

    def _choca(self, peligros, acciones):
        """Primer cuadro en el que algo le da si hace `acciones` (anda, salta, agacha, quieto o vuelve); N si nada."""
        x, y = self.x(), 0x8C - 32 * self.planta()
        d = 2 if self.lado == "der" else -2
        aire, agachado = 0, self.mem[KELLY + 6] == 0x10
        for t in range(N):
            alto, ancho, yy = 8, 3 if agachado else 6, y + (2 if agachado else 0) & 0xFF
            for p in peligros:
                ox, oy, ve = p[t]
                if ve and tocan(x, yy, ancho, alto, ox, oy, p[-1].ancho, p[-1].alto):
                    return t
            if x >= 0xF3 or x < 0x0E:                                  # cambia de pantalla, pero el choque se ha mirado antes
                return N
            que = "salta" if aire else acciones[min(t, len(acciones) - 1)]
            if que == "salta":
                y += SALTO[aire]
                aire = (aire + 1) % 30
                agachado = False
                x += d
            else:
                agachado = que == "agacha"
                x += d if que == "anda" else -d if que == "vuelve" else 0
        return N

    def decide(self):
        """Las teclas de este cuadro."""
        if self.estado() & 0x80:
            self.pulsado = 0
            return [self.lado] if self.estado() & 4 else []
        if self.pulsado:                                               # el salto hay que sostenerlo hasta que se lea
            self.pulsado -= 1
            return [self.lado, "espacio"]
        pel = self._peligros()
        antes = [self.hacia] * RETRASO
        if not pel or self._choca(pel, antes + ["anda"]) >= 60:
            return self._haz("anda")
        # salvar el primero basta: el siguiente se piensa al caer
        for w in ESPERAS:
            if self._choca(pel, antes + ["anda"] * w + ["salta"] + ["anda"]) >= w + 34 + RETRASO:
                return self._haz("anda" if w else "salta")
        for w in ESPERAS:
            for n in (8, 16, 24, 40, 60):
                if self._choca(pel, antes + ["anda"] * w + ["agacha"] * n + ["anda"]) >= w + n + 24:
                    return self._haz("anda" if w else "agacha")
        for q in ("quieto", "vuelve"):
            for n in (4, 8, 12, 20, 30, 45):
                if self._choca(pel, antes + [q] * n + ["salta"]) >= n + 34:
                    return self._haz(q)
        return self._haz(max(("anda", "quieto", "vuelve", "agacha"), key=lambda q: self._choca(pel, antes + [q])))

    hacia, pulsado = "anda", 0
    lado = "izq"

    def _haz(self, q):
        self.hacia = q if q != "salta" else "anda"
        self.pulsado = 3 if q == "salta" else 0
        otro = "der" if self.lado == "izq" else "izq"
        return {"anda": [self.lado], "salta": [self.lado, "espacio"], "agacha": ["abajo"], "quieto": [],
                "vuelve": [otro]}[q]

    def objetivo(self):
        """Hacia donde hay que ir: si el ladron esta mas arriba, a la escalera; si esta en la planta, a por el."""
        m = self.mem
        f, lf = self.planta(), m[0xE171]
        if lf == f:
            quien = (m[0xE168], m[LADRON + 4]) > (self.pantalla(), self.x())
            return "der" if quien else "izq"
        return "der" if f & 1 else "izq"

    def cuadro_jugado(self, cada=None, lado=None):
        l = lado or self.objetivo()
        if l != self.lado and not self.estado() & 0x80:
            self.lado = l
        self.pulsa(*self.decide())
        self.un_cuadro()
        if cada:
            cada(self)


if __name__ == "__main__":
    import time
    for nivel in [int(x) for x in sys.argv[1:]] or [1]:
        g, t = Partida(nivel), time.time()
        cad, n0 = "", g.mem[0xE16A]
        v = g.vidas()
        for c in range(9000):
            g.cuadro_jugado()
            s = "f%dp%d " % (g.planta(), g.pantalla())
            if not cad.endswith(s):
                cad += s
            if g.mem[0xE16A] != n0 or g.vidas() != v:
                break
        print("nivel", nivel, "cuadros", c, "tiempo", g.reloj(), "puntos", g.puntos(), "vidas", g.vidas(),
              "nivel ahora", g.mem[0xE16A] + 1, "golpes", [s for s in g.sonidos if s[1] == 6], "%.0fs" % (time.time() - t))
        print(cad)
