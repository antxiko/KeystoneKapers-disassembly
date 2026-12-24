#!/usr/bin/env python3
"""Los formatos de Keystone Kapers, leidos de la ROM sin ejecutar nada. Lo que sale de aqui se compara con la VRAM del
cartucho en marcha en tests/test_juego.py.

    desempaqueta(a, n)   un bloque comprimido de n bytes que empieza en a (0x1BC4)
    plantilla(n)         los 8 bytes con los que nace el objeto n (0x150A)
    forma(a)             de que piezas se compone un objeto y lo que mide para los choques (0x1419, 0x14B3, 0x155B)
    pasos(n)             la lista de movimientos n (0x1386)
    fotogramas(t)        {postura: [[dibujos] ...]} del tipo t (0x13F1)
    clase_por_nivel()    que plantilla sale en cada una de las cuatro clases de sitio, nivel a nivel (0x0BB0)
    sonido(n)            [(que, periodo, volumen, cuadros)] del sonido n (0x188B, 0x18D3)
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "keystonekapers.rom"), "rb") as _f:
    ROM = _f.read()[:0x4000]

PANTALLAS = 8
PLANTAS = 4
TIPOS = {0: "kelly", 1: "ladron", 2: "pelota", 3: "radio", 4: "carrito", 5: "avioneta", 6: "bolsa", 7: "maletin",
         8: "escalera_derecha", 9: "escalera_izquierda", 10: "ascensor"}


def w(a):
    return ROM[a] | ROM[a + 1] << 8


def s8(v):
    return v - 256 if v > 127 else v


def desempaqueta(a, n):
    """0x1BC6: 00-3F, tantos bytes tal cual; 40-7F, el byte siguiente repetido; 80-9F, ceros; A0-BF (y E0-FF), 0xFF."""
    fin, out = a + n, bytearray()
    while a != fin:
        c = ROM[a]
        a += 1
        if c & 0x80:
            out += (b"\xff" if c & 0x20 else b"\0") * (c & 0x1F)
        elif c & 0x40:
            out += ROM[a:a + 1] * (c & 0x3F)
            a += 1
        else:
            out += ROM[a:a + c]
            a += c
    return bytes(out)


def pantalla(n):
    """Los caracteres de la pantalla n (0 a la izquierda del edificio, 7 a la derecha): filas 2 a 20 (0x09D5)."""
    return desempaqueta(w(0x0826 + 4 * n), w(0x0828 + 4 * n))


def plantilla(n):
    p = w(0x03F5 + 2 * n)
    return ROM[p:p + 8]


def forma(a):
    """(medio ancho, medio alto, piezas). Pieza de sprite: (dx, dy, color); de caracteres: desplazamiento en la tabla."""
    n = ROM[a]
    if a < 0x046A:
        piezas = [(s8(ROM[a + 3 + 3 * k]), s8(ROM[a + 4 + 3 * k]), ROM[a + 5 + 3 * k]) for k in range(n)]
    else:
        piezas = [(w(a + 3 + 2 * k) ^ 0x8000) - 0x8000 for k in range(n)]
    return ROM[a + 1], ROM[a + 2], piezas


def pasos(n):
    p = w(0x068C + 2 * n)
    return [(s8(ROM[p + 1 + 2 * k]), s8(ROM[p + 2 + 2 * k])) for k in range(ROM[p])]


FORMA = {0: 0x0425, 1: 0x043D, 2: 0x0458, 3: 0x04A0, 4: 0x045E, 5: 0x0464, 6: 0x044C, 7: 0x0452, 8: 0x0485, 9: 0x046A,
         10: 0x04AB}


def fotogramas(t):
    a, fin = w(0x0810 + 2 * t), min([w(0x0810 + 2 * k) for k in range(11) if w(0x0810 + 2 * k) > w(0x0810 + 2 * t)]
                                    + [0x0810])
    n = ROM[FORMA[t]]
    out = {}
    while a < fin:
        post, cuantos = ROM[a], ROM[a + 1]
        out[post] = [list(ROM[a + 2 + n * k:a + 2 + n * k + n]) for k in range(cuantos)]
        a += 2 + n * cuantos
    return out


def mapa():
    """Lo que hay en cada planta y pantalla al empezar: 0 nada, 1 a 4 las clases de estorbo, 7 y 8 las escaleras."""
    return [list(ROM[0x0846 + 8 * f:0x084E + 8 * f]) for f in range(PLANTAS)]


def clase_por_nivel(niveles=16):
    """[[plantilla de la clase 1, 2, 3, 4]] del nivel 1 en adelante; 2 es "nada"."""
    c, out = [2, 2, 2, 2], []
    for n in range(niveles):
        if n < 16:
            c[n & 3] = ROM[0x0866 + n]
        out.append(list(c))
    return out


def grupo(p):
    """Las plantillas que salen juntas: el bit 4 de la segunda casilla pide la siguiente (0x0C8C)."""
    out = [p]
    while plantilla(out[-1])[1] & 0x10 and len(out) < 3:
        out.append(out[-1] + 1)
    return out


def sonido(n):
    a, out = w(0x30D0 + 4 * (n - 1)), []
    while ROM[a] != 0x10:
        c = ROM[a]
        if c & 0x20:
            out.append(("silencio", 0, 0, c & 0x1F))
            a += 1
        else:
            out.append(("nota", ROM[a + 1] | (ROM[a + 2] & 15) << 8, 15 - (ROM[a + 2] >> 4), ROM[a + 3]))
            a += 4
    return out


def canal(n):
    """0, 1 y 2: los tres tonos; 3: el ruido (0x198D)."""
    return (w(0x30D2 + 4 * (n - 1)) - 0xE00D) // 10
