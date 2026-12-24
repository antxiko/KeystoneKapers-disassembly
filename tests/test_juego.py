"""Lo dibujado desde la ROM y lo que se cuenta del juego, contra el cartucho en marcha en tools/cartucho_run.py.
Necesita PIL y numpy para lo demas de tools/, pero no una BIOS: el cartucho no la usa."""
import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "tools"))
import coteja as C  # noqa: E402
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402
from cartucho_run import Cartucho  # noqa: E402
from escenas import coloca, coloca_ladron, situa, sonado  # noqa: E402
from partida import KELLY, LADRON, Partida  # noqa: E402

BUCLE = 0x0199


def arranca(**k):
    """El titulo dura un cuadro (0xE0DC) para no esperarlo."""
    g = Cartucho(**k)
    g.hasta(0x013C)
    g.mem[0xE0DC:0xE0DE] = b"\x01\x00"
    return g


def vuelta(g, n=1):
    for _ in range(n):
        g.paso()
        g.hasta(BUCLE)


def botin(m):
    """La pantalla del botin de cada planta."""
    return [[k for k in range(8) if m[0xE17F + 8 * f + k] in (5, 6)] for f in range(4)]


class Pantallas(unittest.TestCase):
    def test_titulo(self):
        """Las cuatro posiciones de las bombillas."""
        g = Cartucho()
        g.cuadros(40)
        vistas = set()
        for _ in range(16):
            g.cuadros(1)
            k = g.mem[0xE1C1]
            vistas.add(k)
            self.assertEqual(C.distintos(P.titulo(k), g, False), 0, k)
        self.assertEqual(vistas, {0, 1, 2, 3})

    def test_dibujos_y_colores(self):
        """Caracteres, colores y los dos juegos de sprites, byte a byte."""
        g, p = arranca(), P.base()
        g.hasta(BUCLE)
        P.marcador(p)
        for a, b in ((0x0000, 0x0800), (0x2000, 0x2020), (0x3000, 0x4000)):
            self.assertEqual(bytes(g.vdp.vram[a:b]), bytes(p.v[a:b]), hex(a))

    def test_las_ocho_pantallas_con_sus_estorbos(self):
        """Niveles 1, 6, 11 y 16, tres cuadros de cada pantalla: 96 fotos. tools/coteja.py hace los 16 niveles."""
        g = C.en_marcha()
        for nivel in (1, 6, 11, 16):
            C.pon_nivel(g, nivel)
            for n in range(8):
                self.assertEqual(C.compara(g, nivel, n, (n + nivel) & 1), [0, 0, 0], (nivel, n))

    def test_partida_entera(self):
        """Jugando de verdad: fondo, estorbos, botin, Kelly, el ladron, el ascensor, el radar y el marcador."""
        g, fotos = Partida(1), 0
        m = g.mem
        for _ in range(12):
            for _ in range(70):
                g.cuadro_jugado()
            g.hasta(BUCLE)
            if m[0xE164] != 2:                                         # el radar se acaba de poner (0x01CF)
                vuelta(g, (2 - m[0xE164]) % 4)
            if g.estado() & 0x80 or m[0xE164] != 2:                    # en el aire, o recien entrado en otra pantalla
                continue
            p = P.fondo(g.pantalla())
            p.v[0x1800:0x1B00] = g.vdp.vram[0x1800:0x1B00] if g.pantalla() in (0, 7) else p.v[0x1800:0x1B00]
            p.regs[6] = 6 if g.estado() & 1 else 7
            P.suelo(p, g.pantalla())
            P.pie(p)
            P.marcador(p, g.vidas(), g.reloj(), g.puntos())
            for k in range(12):
                a = 0xE04B + 11 * k
                if m[a] & 0x80:
                    self._ultimo(p, m[a:a + 11])
            if m[0xE168] == g.pantalla():
                self._ultimo(p, m[LADRON:LADRON + 11])
            self._ultimo(p, m[KELLY:KELLY + 11])
            if g.pantalla() == 3:
                p.v[0x1800:0x1B00] = g.vdp.vram[0x1800:0x1B00]
            P.radar(p, (g.x(), m[KELLY + 5], g.pantalla()), (m[LADRON + 4], m[LADRON + 5], m[0xE168]), m[0xE0D4])
            self.assertEqual(C.distintos(p, g), 0, (g.pantalla(), g.cuadro))
            fotos += 1
        self.assertGreater(fotos, 5)

    @staticmethod
    def _ultimo(p, o):
        o = bytearray(o)
        q = F.fotogramas(o[0] & 0x3F).get(o[6])
        P.dibuja(p, o, (o[9] - 1) % len(q))


class Reglas(unittest.TestCase):
    def test_velocidades(self):
        """Kelly, dos puntos por cuadro; el ladron, uno de media."""
        g = Partida(1)
        g.pulsa("izq")
        g.cuadros(8)
        x, l = g.x(), g.mem[LADRON + 4]
        vuelta(g, 24)
        self.assertEqual(x - g.x(), 48)
        self.assertEqual(abs(g.mem[LADRON + 4] - l), 24)

    def test_el_segundo_dura_dos(self):
        g = Partida(1)
        g.mem[0xE178] = 0
        t = []
        for _ in range(500):
            a = g.reloj()
            vuelta(g)
            if g.reloj() != a:
                t.append(g.cuadro)
        self.assertEqual({b - a for a, b in zip(t, t[1:])}, {120})

    def test_un_nivel_entero_con_las_teclas(self):
        """El nivel 16 desde la pantalla 7 hasta atrapar al ladron en la azotea, sin un golpe, y sus puntos."""
        g = Partida(16)
        while g.mem[0xE16A] == 15:
            g.cuadro_jugado()
            self.assertEqual(g.vidas(), 3)
        self.assertFalse(sonado(g, 6))
        antes, quedan = g.puntos(), g.reloj()
        g.pulsa()
        g.hasta(0x016F)
        self.assertEqual(g.puntos() - antes, 200 * quedan)             # el 16 es el ultimo de los de 200

    def test_los_niveles_se_acaban_en_el_16(self):
        """Los 16 repartos de estorbos, tal como quedan en 0xE1A0; el 17, el 18 y el 40 son como el 16."""
        g = C.en_marcha()
        m, esperado = g.mem, F.clase_por_nivel(16)
        for n in range(16):
            m[0xE16A] = n
            g.pc, g.sp = 0x016F, 0xE20A
            g.hasta(0x0175)
            self.assertEqual(list(m[0xE1A0:0xE1A4]), esperado[n], n + 1)
        for n in (16, 17, 39):
            m[0xE16A] = n
            g.pc, g.sp = 0x016F, 0xE20A
            g.hasta(0x0175)
            self.assertEqual(list(m[0xE1A0:0xE1A4]), esperado[15])
        self.assertEqual(esperado[12], esperado[13])
        self.assertEqual(esperado[13], esperado[14])

    def test_puntos_por_segundo(self):
        """100, 200 y 300; y despues del nivel 256 vuelve el 1, con los estorbos de las clases 2 a 4 como estaban."""
        g = C.en_marcha()
        for nivel, puntos in ((1, 100), (8, 100), (9, 200), (16, 200), (17, 300), (255, 300), (256, 100)):
            C.pon_nivel(g, nivel)
            g.mem[0xE1AA:0xE1AD], g.mem[0xE1A9] = bytes(3), 0x02
            g.pc, g.sp = 0x11A9, 0xE200
            g.hasta(0x016F)
            self.assertEqual(int(bytes(g.mem[0xE1AA:0xE1AD])[::-1].hex()), 2 * puntos, nivel)
        self.assertEqual(g.mem[0xE16A], 0)
        g.hasta(0x0175)
        self.assertEqual(list(g.mem[0xE1A0:0xE1A4]), [20, 8, 11, 18])

    def test_los_estorbos_dan_la_vuelta(self):
        """La avioneta que sale por la izquierda entra por la derecha y vuelve a dar."""
        g = Partida(4)
        situa(g, 1, 3, 0x0F, "der", (2, 1, 0x80))
        a, pasada = 0xE04B + 33 + 4, False
        while not sonado(g, 7):
            pasada = pasada or g.mem[a] < g.x() - 12
            g.pulsa("abajo" if g.x() >= 0x50 and not pasada else "der")
            g.un_cuadro()
            self.assertEqual(g.pantalla(), 3)
        self.assertTrue(pasada and g.x() > 0xC0)

    def test_golpe_nueve_segundos(self):
        """Y mientras se cobra, el ladron y los estorbos no se mueven."""
        g = Partida(1)
        coloca(g, 0, 6, 0xF1, "izq")
        g.pulsa("izq")
        g.hasta(0x168B)
        t, l, c = g.reloj(), g.mem[LADRON + 4], g.cuadro
        g.hasta(0x112E)
        self.assertEqual((t - g.reloj(), g.mem[LADRON + 4] - l), (9, 0))
        self.assertIn(g.cuadro - c, (36, 37))
        self.assertEqual(sum(g.mem[0xE04B + 11 * k] for k in range(3)), 0)

    def test_agachado_no_le_da_la_avioneta_y_de_pie_si(self):
        for teclas, pierde in ((["abajo"], False), ([], True), (["espacio"], True)):
            g = Partida(4)
            situa(g, 1, 3, 0x40, "der", (2, 1, 0x80))
            g.mem[0xE178] = 0
            g.pulsa(*([] if teclas == ["espacio"] else teclas))
            for _ in range(130):
                if teclas == ["espacio"] and g.mem[0xE04B + 33 + 4] < 0x54:
                    g.pulsa("espacio")
                g.un_cuadro()
                if sonado(g, 7):
                    break
            self.assertEqual(sonado(g, 7), pierde, teclas)

    def test_vida_extra_y_tope_de_tres(self):
        for vidas, quedan in ((1, 2), (2, 3), (3, 3)):
            g = Partida(1)
            coloca(g, 0, 4, 0xD0, "izq")
            g.mem[0xE1AA:0xE1AD], g.mem[0xE1A8] = b"\x50\x99\x00", vidas
            while not sonado(g, 4):
                g.cuadro_jugado(lado="izq")
            self.assertEqual((g.puntos(), g.vidas()), (10000, quedan))

    def test_marcador_lleno(self):
        """De 999.950 y un maletin: 999999, musica de atrapar y fin de la partida, con tres vidas de reserva."""
        g = Partida(1)
        coloca(g, 0, 4, 0xD0, "izq")
        g.mem[0xE1AA:0xE1AD] = b"\x50\x99\x99"
        while not g.mem[0xE179]:
            g.cuadro_jugado(lado="izq")
        self.assertEqual((g.puntos(), g.vidas()), (999999, 3))
        self.assertTrue(sonado(g, 10) and not sonado(g, 7))


class Ladron(unittest.TestCase):
    def test_se_escapa_por_la_azotea(self):
        g = Partida(1)
        coloca(g, 3, 7, 0x20, "der")
        coloca_ladron(g, 3, 7, 0xC0)
        g.mem[0xE178] = 0
        g.hasta(0x11E7)
        g.hasta(0x016F)
        self.assertEqual((g.vidas(), g.mem[0xE16A]), (2, 0))

    def test_no_se_le_acorrala_en_una_escalera(self):
        """0x098F: al entrar Kelly en la pantalla de la escalera por su planta, el ladron aparece en la de arriba."""
        for planta, pantalla, x, lado in ((0, 0, 0xB0, "izq"), (1, 7, 0x50, "der"), (2, 0, 0xB0, "izq")):
            g = Partida(1)
            coloca(g, planta, abs(pantalla - 1), 0x20 if lado == "izq" else 0xE0, lado)
            coloca_ladron(g, planta, pantalla, x)
            g.mem[0xE178] = 0
            g.hasta(0x0175)
            g.hasta(BUCLE)                                             # otra vez: la escalera de la 7 lo ha podido coger
            coloca(g, planta, abs(pantalla - 1), 0x20 if lado == "izq" else 0xE0, lado)
            g.pulsa(lado)
            while g.pantalla() != pantalla:
                self.assertEqual(g.mem[0xE171], planta)
                coloca_ladron(g, planta, pantalla, x)
                g.un_cuadro()
            g.hasta(BUCLE)
            self.assertEqual(g.mem[0xE171], planta + 1)
            lejos = g.mem[LADRON + 4] if lado == "izq" else -g.mem[LADRON + 4] & 0xFF
            self.assertGreaterEqual(lejos, 0x80 if planta < 3 else 0)

    def test_su_planta_queda_sin_estorbos(self):
        """0x0C1E: si Kelly y el ladron coinciden en planta y pantalla al entrar, alli no hay nada."""
        for l, hay in ((0, False), (1, True)):
            g = C.en_marcha()
            coloca(g, 0, 2, 0xE8, "izq")
            coloca_ladron(g, l, 2, 0x20)
            g.mem[0xE17F:0xE19F] = F.ROM[0x0846:0x0866]
            g.hasta(0x0175)
            g.hasta(BUCLE)
            self.assertEqual(any(g.mem[0xE04B + 11 * k] for k in range(3)), hay)

    def test_quieto_en_el_rincon_de_la_planta_baja(self):
        g = Partida(1)
        coloca(g, 0, 7, 0x40, "der")
        coloca_ladron(g, 0, 7, 0xE8)
        g.mem[0xE178] = 0
        vuelta(g, 60)
        self.assertEqual((g.mem[0xE171], g.mem[0xE168]), (0, 7))
        x = g.mem[LADRON + 4]
        vuelta(g, 40)
        self.assertEqual(g.mem[LADRON + 4], x)


class Ascensor(unittest.TestCase):
    def test_recorrido(self):
        """Baja, primera, segunda, primera... 128 + 6 + 120 + 6 cuadros; nunca la azotea."""
        g = Partida(1)
        g.mem[0xE178], plantas, t = 0, [], []
        while len(plantas) < 6:
            vuelta(g)
            g.mem[0xE1A9] = 0x50
            coloca_ladron(g, 1, 3, 0x80)
            if g.mem[0xE1C3] == 3 and g.mem[0xE1C2] == 0x78:
                plantas.append(g.mem[0xE173])
                t.append(g.cuadro)
        self.assertEqual(plantas[:6], [1, 2, 1, 0, 1, 2] if plantas[0] == 1 else [2, 1, 0, 1, 2, 1])
        self.assertEqual({b - a for a, b in zip(t, t[1:])}, {260})

    def test_puerta_del_ascensor(self):
        """Un viaje entero visto desde la pantalla 3: los fotogramas de abrir y cerrar, y la puerta cerrada del edificio."""
        g = Partida(1)
        g.mem[0xE0D8] = 2                                              # la abierta; al empezar aun no se ha dibujado nunca
        situa(g, 0, 3, 0xD0, "izq", (2, 1, 0x80))
        g.mem[0xE178], vistos = 0, set()
        for _ in range(280):
            vuelta(g)
            o = P.objeto(23)
            o[5] = 0x69 + 32 - 32 * g.mem[0xE173]
            c = 0x1800 + (o[5] & 0xF8) * 4 + (o[4] >> 3)
            hay = [g.vdp.vram[c + d] for d in F.forma(F.FORMA[10])[2]]
            cerrada = [P.fondo(3).v[c + d] for d in F.forma(F.FORMA[10])[2]]
            t = F.fotogramas(10)
            posibles = {1: [cerrada, t[1][2]], 2: [cerrada] + t[0], 3: [t[0][2]], 4: [t[0][2]] + t[1]}[g.mem[0xE1C3]]
            self.assertIn(hay, posibles)
            vistos.add(tuple(hay))
        self.assertTrue({tuple(f) for f in t[0] + t[1]} <= vistos)

    def test_dentro_nada_le_toca(self):
        """0x1522: con Kelly dentro no hay choques; el reloj sigue."""
        g = Partida(16)
        coloca(g, 0, 3, 0x80, "izq")
        g.mem[0xE178] = 0
        g.hasta(0x0175)
        g.hasta(BUCLE)
        g.mem[KELLY + 1] = 0x20
        t = g.reloj()
        vuelta(g, 700)
        self.assertFalse(sonado(g, 6) or sonado(g, 7))
        self.assertGreater(t - g.reloj(), 4)


class Azar(unittest.TestCase):
    def test_el_botin_es_el_mismo_en_cada_partida(self):
        """Dos partidas seguidas, la segunda con RETURN, y con esperas distintas: los cuatro primeros repartos."""
        esperado = [[[4], [6], [4], [6]], [[4], [5], [1], [1]], [[1], [1], [2], [4]], [[5], [1], [2], [4]]]
        for espera in (0, 77):
            g = arranca()
            g.mem[0xE0DC] += espera
            for q in esperado:
                g.hasta(0x0175)
                self.assertEqual(botin(g.mem), q)
                g.mem[0xE16A] = 0
                g.pc, g.sp = 0x016F, 0xE20A
            g.hasta(BUCLE)
            g.mem[0xE179] = 0xFF
            g.pulsa("return")
            g.hasta(0x0116)
            g.hasta(0x0175)
            self.assertEqual(botin(g.mem), esperado[0])

    def test_nunca_en_la_0_la_3_ni_la_7(self):
        g, sale = arranca(), set()
        g.hasta(0x0175)
        for _ in range(60):
            for q in botin(g.mem):
                sale |= set(q)
            g.pc, g.sp = 0x016F, 0xE20A
            g.hasta(0x0175)
        self.assertEqual(sale, {1, 2, 4, 5, 6})


class Copias(unittest.TestCase):
    def test_en_ram_se_queda_parado(self):
        g = Cartucho(en_ram=True)
        g.hasta(0x013C)
        g.mem[0xE0DC:0xE0DE] = b"\x01\x00"
        g.hasta(0x0ADF)
        g.cuadros(5)
        while g.pc in (0x0038, 0x0150) or g.pc < 0x0160 and g.pc != 0x0ADF:
            g.paso()
        self.assertEqual(g.pc, 0x0ADF)

    def test_segunda_trampa(self):
        """Quitando solo la primera, al entrar en la pantalla 4 salta a una direccion al azar."""
        g = Cartucho(en_ram=True)
        g.mem[0x0ADD] = 0x18                                           # el jr nz, jr
        g.hasta(0x013C)
        g.mem[0xE0DC:0xE0DE] = b"\x01\x00"
        g.hasta(BUCLE)
        self.assertEqual(g.mem[0x09F3], 0)
        g.mem[0xE166] = 4
        g.hasta(0x0959)
        c = Partida(1)
        c.mem[0xE166] = 4
        c.hasta(0x095A)


class Demostracion(unittest.TestCase):
    def test_apaga_la_pantalla(self):
        """Pasadas 90 demostraciones; RETURN empieza otra partida."""
        g = C.en_marcha()
        g.mem[0xE179], g.mem[0xE1C9] = 0xFF, 0x59
        g.pc, g.sp = 0x016F, 0xE20A
        g.hasta(0x0175)
        self.assertTrue(g.vdp.regs[1] & 0x40)
        g.pc, g.sp = 0x016F, 0xE20A
        g.hasta(0x0B33)
        g.cuadros(200)
        self.assertFalse(g.vdp.regs[1] & 0x40)
        g.pulsa("return")
        g.hasta(0x0175)
        self.assertEqual((g.mem[0xE179], g.mem[0xE1A8]), (0, 3))
        self.assertTrue(g.vdp.regs[1] & 0x40)

    def test_treinta_segundos_y_anda_solo(self):
        g = Partida(1)
        g.mem[0xE1A8], g.mem[0xE1A9], g.mem[0xE178] = 0, 0x01, 0
        g.hasta(0x1251)
        c = g.cuadro
        g.hasta(0x016F)
        self.assertEqual(g.cuadro - c, 1800)
        g.hasta(BUCLE)
        x = g.x()
        vuelta(g, 20)
        self.assertEqual(x - g.x(), 40)


class Teclas(unittest.TestCase):
    def test_pausa_y_stop(self):
        g = Partida(1)
        g.pulsa("izq")
        g.cuadros(20)
        for t in ("esc", None):
            g.pulsa(*([t] if t else []))
            g.cuadros(10)
        x = g.x()
        g.cuadros(60)
        self.assertEqual(g.x(), x)
        g.pulsa("esc")
        g.cuadros(10)
        g.pulsa("izq")
        g.cuadros(20)
        self.assertNotEqual(g.x(), x)
        g.pulsa("stop")
        g.cuadros(5)
        g.pulsa()
        g.hasta(0x011F)

    def test_mando_1(self):
        g = Partida(1)
        x = g.x()
        g.mando(1, "izq")
        g.cuadros(20)
        self.assertLess(g.x(), x)
        g.mando(1, "izq", "boton1")
        g.cuadros(4)
        self.assertTrue(sonado(g, 13))

    def test_el_titulo_no_se_salta(self):
        for teclas in ([], ["espacio", "return"]):
            g = Cartucho()
            g.pulsa(*teclas)
            g.hasta(0x013C)
            c = g.cuadro
            g.hasta(0x00FB)
            self.assertIn(g.cuadro - c, (359, 360))


class SinUso(unittest.TestCase):
    def test_bytes_que_no_se_leen(self):
        """Ni las iniciales, ni la Z, ni los bytes de delante de los graficos, en el arranque y un nivel jugado entero."""
        leidos = set()

        class Mira(Partida):
            def _leer(self, d):
                leidos.add(d & 0xFFFF)
                return super()._leer(d)
        g = Mira(1)
        while g.mem[0xE16A] == 0:
            g.cuadro_jugado()
        self.assertTrue({0x0876, 0x0881, 0x088D, 0x30C7, 0x30D4} <= leidos)
        for a, b in ((0x0882, 0x088D), (0x30C8, 0x30D0), (0x1C1D, 0x1C1E), (0x1F56, 0x1F57), (0x20C8, 0x20C9),
                     (0x225C, 0x225D), (0x2920, 0x2921), (0x2972, 0x2973), (0x2C3F, 0x2C40), (0x2C60, 0x2C61),
                     (0x336C, 0x8000)):
            self.assertEqual([hex(x) for x in range(a, b) if x in leidos], [], hex(a))


class Sonido(unittest.TestCase):
    def test_notas(self):
        """El periodo de cada nota del formato es el que llega al PSG; suenan los que se publican."""
        import psg_sintesis as ps
        import sonidos as S
        for n in range(1, 19):
            c = S.captura([(0, n)])
            if n == 14:
                self.assertTrue(ps.sonido_mudo(c))
                continue
            self.assertFalse(ps.sonido_mudo(c), n)
            k, r, t, canal = 0, {}, 0, F.canal(n)
            for que, periodo, vol, dura in F.sonido(n):
                r.update(dict(c[t]))
                if que == "nota" and canal < 3:
                    self.assertEqual(r[2 * canal] | r[2 * canal + 1] << 8, periodo, (n, k))
                    self.assertEqual(r[8 + canal], vol, (n, k))
                elif que == "nota":
                    self.assertEqual((r[6], r[10]), (periodo & 0xFF, vol))
                for e in c[t + 1:t + dura]:
                    r.update(dict(e))
                t += dura
                k += 1


if __name__ == "__main__":
    unittest.main()
