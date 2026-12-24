"""El listado y los formatos, sin ejecutar el juego y sin numpy ni PIL: lo corre cualquier python3."""
import hashlib
import json
import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


with open(os.path.join(RAIZ, "keystonekapers.rom"), "rb") as _f:
    VOLCADO = _f.read()
ASM = lee("src", "keystonekapers.asm")
NOTAS = lee("src", "keystonekapers.notes")


def w(a):
    return VOLCADO[a] | VOLCADO[a + 1] << 8


def instrucciones():
    """[(direccion, texto, comentario)] de lo que el listado da como programa."""
    out = []
    for ln in ASM.splitlines():
        m = re.match(r"^\t([^;]*?)\s*;([0-9a-f]{4})\b(.*)$", ln)
        if m and not m.group(1).startswith("def"):
            out.append((int(m.group(2), 16), m.group(1), m.group(3).strip(" ;")))
    return out


INS = instrucciones()
TXT = {a: t for a, t, _ in INS}


class Rom(unittest.TestCase):
    def test_volcado(self):
        self.assertEqual(hashlib.sha256(VOLCADO).hexdigest(),
                         "985bc0462aeef1d7ff5f3073d38b3d147f395eab3bbbd7a8cb77f13870fabc3b")

    def test_las_dos_mitades_son_iguales(self):
        self.assertEqual(len(VOLCADO), 0x8000)
        self.assertEqual(VOLCADO[:0x4000], VOLCADO[0x4000:])

    def test_cabecera(self):
        self.assertEqual(VOLCADO[:4], b"AB\x10\x00")
        self.assertEqual((VOLCADO[0x10], w(0x11)), (0xC3, 0x0068))
        self.assertEqual((VOLCADO[0x38], w(0x39)), (0xC3, 0x0150))

    def test_ningun_salto_a_la_segunda_mitad(self):
        for a, t, _ in INS:
            m = re.match(r"(?:call|jp|jr|djnz)\b.*\b0([4-7][0-9a-f]{3})h$", t)
            self.assertIsNone(m, "%04X %s" % (a, t))


class Listado(unittest.TestCase):
    def test_los_bytes_de_datos_del_listado_son_los_de_la_rom(self):
        n = 0
        for ln in ASM.splitlines():
            m = re.match(r"^\tdef([bw]) ([^;\t]*)\s*; ([0-9a-f]{4})", ln)
            if not m:
                continue
            a = int(m.group(3), 16)
            for v in re.findall(r"0([0-9a-f]+)h", m.group(2)):
                if m.group(1) == "b":
                    self.assertEqual(VOLCADO[a], int(v, 16), hex(a))
                    a, n = a + 1, n + 1
                else:
                    self.assertEqual(w(a), int(v, 16), hex(a))
                    a, n = a + 2, n + 2
        traza = json.loads(lee("work", "keystonekapers.trace.json"))
        self.assertEqual(n, 0x4000 - traza["report"]["code_bytes"])

    def test_mitad_comentada(self):
        con = sum(1 for _, _, c in INS if c)
        self.assertGreaterEqual(100 * con / len(INS), 50)

    def test_rutinas_con_nombre(self):
        self.assertEqual([t for _, t, _ in INS if re.match(r"call .*L_[0-9A-F]{4}", t)], [])

    def test_datos_con_nombre(self):
        self.assertNotIn("DATOS sin identificar", ASM)

    def test_nada_de_otros_juegos(self):
        """tests/test_web.py no se mira: es del coordinador y lleva la lista de nombres."""
        malas = re.compile(r"beamrider|decathlon|butamaru|eggerland|platillo|torpedo|\bconsola\b|\bHAL\b", re.I)
        for carpeta in ("src", "tools", "tests"):
            for f in sorted(os.listdir(os.path.join(RAIZ, carpeta))):
                if f.endswith((".py", ".sh", ".notes", ".asm", ".entries")) and f not in ("test_listado.py", "test_web.py"):
                    m = malas.search(lee(carpeta, f))
                    self.assertIsNone(m, "%s: %s" % (f, m and m.group()))


class Hallazgos(unittest.TestCase):
    def test_no_usa_la_bios(self):
        """Todo call, jp, jr o djnz cae en una instruccion del propio listado, y no toca los puertos de paginas."""
        for a, t, _ in INS:
            m = re.match(r"(?:call|jp|jr|djnz)\b(?!.*\().*?(\w+)$", t)
            if m:
                self.assertNotRegex(m.group(1), r"^0[0-9a-f]{4}h$", "%04X %s" % (a, t))
            self.assertNotRegex(t, r"0a8h", "%04X %s" % (a, t))

    def test_formato_comprimido(self):
        """Cada bloque acaba justo donde dice su longitud y ocupa lo que ocupa."""
        for a, n, sale in ((0x2921, 0x51, 0x158), (0x2973, 0x2CC, 0x5D8), (0x225D, 0x13D, 0x300), (0x1C1E, 0x338, 0x500),
                           (0x1F57, 0x171, 0x2E0), (0x20C9, 0x173, 0x2E0), (0x2D95, 0x143, 0x300)):
            self.assertEqual(len(F.desempaqueta(a, n)), sale, hex(a))
        for n in range(8):
            self.assertIn(len(F.pantalla(n)), (544, 545))
        self.assertEqual((F.pantalla(5), F.pantalla(6)), (F.pantalla(1), F.pantalla(2)))

    def test_tablas(self):
        self.assertEqual(F.forma(0x0425)[:2], (6, 8))
        self.assertEqual(F.forma(0x0431)[:2], (3, 8))
        self.assertEqual([len(v) for v in F.fotogramas(0).values()], [1, 16, 1, 1, 1])
        self.assertEqual(len(F.pasos(4)), 30)
        self.assertEqual(sum(dy for _, dy in F.pasos(8)), -32)
        self.assertEqual([F.pasos(k)[0][0] for k in (3, 11, 13, 15)], [2, 4, 6, 8])

    def test_niveles(self):
        c = F.clase_por_nivel(20)
        self.assertEqual(c[0], [20, 2, 2, 2])
        self.assertEqual(c[15], [21, 8, 11, 18])
        self.assertEqual(c[12], c[14])
        self.assertEqual(c[16:], [c[15]] * 4)

    def test_sonidos_pedidos(self):
        """Todas las llamadas a 0x188B llevan el numero delante (`ld a,n` y `ld b,a`); el 1 y el 14 no los pide nadie."""
        pedidos = set()
        for k, (a, t, _) in enumerate(INS):
            if t == "call suena":
                m = re.match(r"ld a,0([0-9a-f]+)h", INS[k - 2][1])
                self.assertEqual((INS[k - 1][1], bool(m)), ("ld b,a", True), hex(a))
                pedidos.add(int(m.group(1), 16))
        self.assertEqual(sorted(set(range(1, 19)) - pedidos), [1, 14])

    def test_iniciales_sin_lector(self):
        self.assertEqual(VOLCADO[0x0882:0x088D], b"JRA,PCK,JGH")
        for a in range(0x3FFF):
            self.assertFalse(0x0882 <= w(a) < 0x088D and a in TXT and TXT[a].startswith("ld"), hex(a))
        for a, t, _ in INS:
            for v in re.findall(r"\b0([0-9a-f]{4})h\b", t):
                self.assertFalse(0x0882 <= int(v, 16) < 0x088D, hex(a))

    def test_trampas_contra_copias(self):
        self.assertEqual(TXT[0x0AD6], "ld (00ae2h),a")
        self.assertEqual(TXT[0x0ADF], "jr L_0ADF")
        self.assertEqual((TXT[0x0953], TXT[0x0956], TXT[0x0959]), ("ld a,r", "ld a,r", "jp (hl)"))
        self.assertEqual(VOLCADO[0x09F3], 0x4A)

    def test_codigo_sin_llamadas(self):
        """Ninguna palabra de los 16 KB vale 0x185C, 0x0D16 ni 0x020A (en 0x03ED hay un 0A 02, pero son el tipo y
        el estado del ascensor), ni ningun salto lleva alli."""
        for d in (0x185C, 0x0D16, 0x020A):
            self.assertEqual([hex(a) for a in range(0x3FFF) if w(a) == d and a != 0x03ED], [])
            self.assertFalse(re.search(r"\t(?:call|jp|jr|djnz) .*(?:L_%04X|lee_vram_sin_uso)\b" % d, ASM))


if __name__ == "__main__":
    unittest.main()
