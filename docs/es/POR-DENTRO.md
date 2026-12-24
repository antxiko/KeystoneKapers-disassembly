# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `keystonekapers.rom` (32.768 bytes, sha1 `fb4724b8159beae132f89f394f71ce3934a61ae2`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listado, reensamblado byte a byte y comprobaciones
    make test         # las pruebas (las del juego necesitan PIL y numpy, y tardan 10 minutos)
    make imagenes     # las imágenes de la web
    make gif          # los GIF
    make musica       # los MP3 (necesita lameenc)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes del cartucho | 16.384 |
| de ellos, código | 5.590 |
| y datos, con nombre | 10.794 |
| de los datos, relleno del final | 3.220 |
| bytes sin identificar | 0 |
| instrucciones | 2.688 |
| instrucciones comentadas | 1.404 (52,2 %) |
| rutinas y etiquetas | 332 |

Los 16 niveles en las 8 pantallas, 384 fotos dibujadas desde la ROM, son iguales punto por punto que las del cartucho ejecutado. Todo está medido en nuestro emulador, no en un MSX real.

## En el sitio de la BIOS

El volcado tiene 32 KB, pero son los mismos 16 KB dos veces. La BIOS busca los cartuchos en 0x4000, encuentra la segunda copia, y esa le manda saltar a la primera, que está justo donde vive ella. Desde ahí el juego va por su cuenta: tiene su propia interrupción y habla directamente con el vídeo, el sonido y el teclado. No llama a la BIOS nunca.

## Todo son objetos

El policía, el ladrón, los doce estorbos y el ascensor son **catorce fichas de once bytes**, todas iguales: qué es, dónde está, hacia dónde va, en qué fotograma. Las mueve una sola rutina (`da_un_paso`, 0x1386) y las dibuja otra (`dibuja_objeto`, 0x13C2).

Los movimientos son listas de pasos. El salto son 30; la subida por la escalera, 34.

## Dos juegos de sprites

El policía tiene dibujos distintos a cada lado. Al girarse, el juego no cambia su dibujo: cambia **de golpe el juego entero de sprites**, con un solo registro del vídeo. Por eso todo lo demás está repetido en los dos.

## Las tareas, por turnos

El bucle principal (`un_cuadro`, 0x0199) mueve en cada cuadro al policía y a los estorbos. Lo demás se turna: en un cuadro le toca al ladrón, en el siguiente al radar. Por eso el ladrón es la mitad de rápido.

## Cómo decide el ladrón

Si está en la planta del policía, corre hacia el otro lado. Si no, va a la escalera que lo aleje (`decide_huida`, 0x0F40). A él los estorbos no le afectan, y puede bajar. En la planta baja, por la derecha, no hay salida: se queda quieto en el rincón.

## Los datos, apretados

Los dibujos y las pantallas van comprimidos: 4.755 bytes que dan 10.096 (`descomprime`, 0x1BC4).
