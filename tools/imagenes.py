#!/usr/bin/env python3
"""Las imagenes fijas y las animaciones sueltas, dibujadas desde la ROM con tools/formatos.py y tools/pinta.py. No ejecuta
nada. Las que llevan `_peq` son la version reducida a la mitad de otra a tamano real.

Uso: imagenes.py <carpeta>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pinta as P  # noqa: E402
import vdp  # noqa: E402
from PIL import Image  # noqa: E402

VERDE, MORADO = 0x80, 0x5E
EDIFICIO = (8, 16, 248, 152)                                           # lo que se ve de cada pantalla: 240 x 136


def amplia(im, z):
    return im.resize((im.width * z, im.height * z), Image.NEAREST)


def tapete(fondo=VERDE):
    p = P.base()
    p.pon(0x1800, bytes([fondo]) * 0x300)
    return p


def suelto(o, caja, k=0, z=4, fondo=VERDE, derecha=False):
    """Un objeto solo, sobre el color de la pared. caja = (ancho, alto) alrededor de su centro."""
    p = tapete(fondo)
    p.regs[6] = 6 if derecha else 7
    o = bytearray(o)
    o[4], o[5], o[8] = 0x80, 0x60, 0
    P.dibuja(p, o, k)
    im = p.imagen().crop((0x80 - caja[0] // 2, 0x60 - caja[1] // 2, 0x80 + caja[0] // 2, 0x60 + caja[1] // 2))
    return amplia(im, z)


def gif(ruta, ims):
    """ims = [(imagen, cuadros de 1/60)]"""
    g = vdp.Gif()
    for im, n in ims:
        g.pon(im, n)
    g.guarda(ruta)


def edificio(nivel=None, cuadros=45):
    """Las ocho pantallas seguidas; con un nivel, sus estorbos, con Kelly andando hacia la izquierda."""
    im = Image.new("RGB", (240 * 8, 136))
    for n in range(8):
        p = P.escena(nivel or 0, n, False, cuadros if nivel else 8, ascensor=1)
        im.paste(p.imagen().convert("RGB").crop(EDIFICIO), (240 * n, 0))
    return im


def doble(im, d, nombre):
    im.save(d + nombre + ".png")
    im.resize((im.width // 2, im.height // 2), Image.BOX).save(d + nombre + "_peq.png")


def fijas(d):
    P.titulo(2).imagen().save(d + "titulo.png")
    doble(edificio(), d, "edificio")
    for n in range(16):
        if n in (13, 14):                                              # iguales que el 13
            continue
        doble(edificio(n + 1), d, "edificio_nivel_%02d" % (n + 1))
    for n in range(8):
        P.escena(0, n, cuadros=8, ascensor=1).imagen().save(d + "pantalla_%d.png" % n)
    # como empieza la partida: Kelly en la pantalla 7 y el ladron en la 3
    p = P.escena(1, 7, cuadros=8, quien=P.kelly(0x7F))
    P.radar(p, (0x7F, 0x8C, 7), (0x88, 0x66, 3), 0x69)
    p.imagen().save(d + "principio.png")
    r = p.imagen().crop((64, 152, 200, 180))
    amplia(r, 4).save(d + "radar.png")
    pie = P.escena(0, 4, cuadros=0)
    a = pie.imagen().crop((96, 176, 168, 192))
    P.pie(pie, True)
    b = pie.imagen().crop((96, 176, 168, 192))
    im = Image.new("RGB", (72, 32))
    im.paste(a.convert("RGB"), (0, 0))
    im.paste(b.convert("RGB"), (0, 16))
    amplia(im, 5).save(d + "firmas.png")
    # caracteres y sprites
    p = P.base()
    p.pon(0x1800, b"\x5f" * 0x300)
    for f in range(8):
        p.pon(0x1800 + 64 * f, bytes(range(32 * f, 32 * f + 32)))
    p.pon(0x1B00, b"\xd0")
    amplia(p.imagen().crop((0, 0, 256, 120)), 2).save(d + "caracteres.png")
    p.v[0x2000:0x2020] = b"\xf1" * 32
    for lado, nombre in ((7, "izquierda"), (6, "derecha")):
        im = Image.new("RGB", (16 * 18 + 2, 4 * 18 + 2), (70, 70, 70))
        for k in range(64):
            q = P.base()
            q.regs[6] = lado
            q.pon(0x1800, b"\x5f" * 0x300)
            q.pon(0x1B00, b"\xd0")
            q.sprite(0, 63, 64, 4 * k, 15)
            q.pon(0x1B04, b"\xd0")
            im.paste(q.imagen().crop((64, 64, 80, 80)).convert("RGB"), (2 + 18 * (k % 16), 2 + 18 * (k // 16)))
        amplia(im, 2).save(d + "sprites_%s.png" % nombre)
    letras = Image.new("RGB", (232, 32), vdp.PALETA[15])
    v = P.titulo().v
    for k in range(58):
        for r in range(8):
            for c in range(8):
                if v[0x100 + 8 * k + r] >> 7 - c & 1:
                    letras.putpixel((8 * (k % 29) + c, 16 * (k // 29) + 4 + r), vdp.PALETA[1])
    amplia(letras, 3).save(d + "letras.png")
    # personajes y objetos
    for nombre, x in (("kelly_de_pie", P.kelly(0)), ("kelly_agachado", P.kelly(0, agachado=True)),
                      ("kelly_saltando", P.kelly(0, postura=4))):
        suelto(x, (24, 32)).save(d + nombre + ".png")
    for nombre, n in (("bolsa", 3), ("maletin", 4), ("pelota", 20), ("radio", 7), ("carrito", 12), ("avioneta", 13)):
        suelto(P.objeto(n), (24, 24)).save(d + nombre + ".png")
    o = P.objeto(7)
    o[6] = 1
    suelto(o, (24, 24), fondo=MORADO).save(d + "radio_azotea.png")


def animaciones(d):
    def k_(post, k, der=False):
        return suelto(P.kelly(0, postura=post, k=k), (24, 32), k, derecha=der)
    gif(d + "anima_kelly_anda.gif", [(k_(2, k), 2) for k in range(0, 16, 2)])
    gif(d + "anima_kelly_anda_derecha.gif", [(k_(2, k, True), 2) for k in range(0, 16, 2)])
    # el salto entero: 30 pasos, con la postura 4
    ims, y = [], 0
    for t, (dx, dy) in enumerate(F.pasos(4)):
        y += dy
        p = tapete()
        o = P.kelly(0x80, postura=4)
        o[5], o[8] = 0x60 + y, 0
        P.dibuja(p, o, 0)
        if t % 2:
            ims.append((amplia(p.imagen().crop((0x74, 0x44, 0x8C, 0x70)), 4), 2))
    p = tapete()
    o = P.kelly(0x80)
    o[5], o[8] = 0x60, 0
    P.dibuja(p, o, 0)
    gif(d + "anima_kelly_salta.gif", ims + [(amplia(p.imagen().crop((0x74, 0x44, 0x8C, 0x70)), 4), 30)])
    for der in (True, False):
        gif(d + "anima_ladron_%s.gif" % ("derecha" if der else "izquierda"),
            [(suelto(P.ladron(0, derecha=der), (28, 36), k), 2) for k in range(8)])
    for n, t in ((5, "izquierda"), (6, "derecha")):
        ims = []
        for k in range(4):
            p = P.fondo(0 if n == 5 else 7)
            o = P.objeto(n)
            o[5] = 0x37 + 96 if n == 5 else 0x37 + 64
            P.dibuja(p, o, k)
            P.suelo(p, 0 if n == 5 else 7)
            ims.append((amplia(p.imagen().crop((88, 104, 192, 160) if n == 5 else (72, 72, 176, 128)), 3), 4))
        gif(d + "anima_escalera_%s.gif" % t, ims)
    ims = []
    for post, k, n in ((0, 0, 2), (0, 1, 2), (0, 2, 60), (1, 0, 2), (1, 1, 2), (1, 2, 60)):
        p = P.fondo(3)
        o = P.objeto(23)
        o[6] = post
        P.dibuja(p, o, k)
        ims.append((amplia(p.imagen().crop((104, 88, 152, 128)), 4), n))
    gif(d + "anima_ascensor.gif", ims)
    for post, fondo, nombre in ((0, VERDE, "radio"), (1, MORADO, "radio_azotea")):
        o = P.objeto(7)
        o[6] = post
        gif(d + "anima_%s.gif" % nombre, [(suelto(o, (24, 24), k, fondo=fondo), 4) for k in range(2)])
    for post, nombre in ((0, "izquierda"), (1, "derecha")):
        o = P.objeto(13)
        o[6] = post
        gif(d + "anima_avioneta_%s.gif" % nombre, [(suelto(o, (24, 24), k), 1.2) for k in range(2)])
    for n, nombre in ((20, "baja"), (22, "alta")):
        e, o, ims = 20, P.objeto(n), []
        o[4], o[5], o[8] = 0x60, 0x70, 0
        for t in range(160):
            e -= 1
            if not e:
                o[7], o[10], e = (o[7] & 0xF8) + (o[7] + 2 & 7), 0, 20
            o[7] |= 1
            P.avanza(o)
            if t >= 80 and t % 2:
                p = tapete()
                q = bytearray(o)
                q[4] = 0x80                                            # aqui solo el bote, sin el avance
                P.dibuja(p, q, 0)
                ims.append((amplia(p.imagen().crop((0x70, 0x40, 0x90, 0x78)), 4), 2))
        gif(d + "anima_pelota_%s.gif" % nombre, ims)
    gif(d + "anima_titulo.gif", [(P.titulo(k).imagen(), 4) for k in range(4)])
    ims = []
    for k in range(16):                                                # 0x1795: la tinta sube de uno en uno
        p = P.fondo(4)
        P.marcador(p, 3, 9, 1250, (14 + k) & 15)
        ims.append((amplia(p.imagen().crop((24, 0, 232, 8)), 3), 6))
    gif(d + "anima_marcador.gif", ims)


if __name__ == "__main__":
    c = (sys.argv[1] if len(sys.argv) > 1 else "work/web").rstrip("/") + "/"
    os.makedirs(c, exist_ok=True)
    fijas(c)
    animaciones(c)
    print(len([f for f in os.listdir(c) if f.endswith((".png", ".gif"))]), "ficheros en", c)
