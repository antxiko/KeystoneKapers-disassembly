# Secretos y fallos

## Dos trampas para las copias

Al empezar la partida, el juego escribe un cero **encima de su propio programa** y mira si ha cambiado (0x0AD4). En el cartucho no puede cambiar, porque es ROM. Si cambia, es que alguien lo ha copiado a la RAM, y entonces se queda dando vueltas para siempre.

Por si alguien encuentra esa y la quita, hay **otra escondida**. Al empezar borra también un segundo byte, y no dice nada. Mucho después, al entrar en la quinta pantalla del edificio, lo mira: si está borrado, salta a una dirección al azar (0x0945). El juego se cuelga lejos del sitio donde está la trampa.

Las dos se han probado aquí, con el programa puesto en RAM. En la cinta de Pony Canyon que hemos mirado, que es otra versión del juego, no están.

## El ladrón hace trampa

![el ladrón sube](../imagenes/ladron_arriba.gif)

Al ladrón **no se le puede acorralar en una escalera**. Si el policía entra en esa pantalla por su misma planta, el juego lo sube de piso en el acto, y si lo tenía muy cerca le regala media pantalla (0x098F). Pasa en las tres escaleras.

## Donde está el ladrón no hay nada

Si el policía entra en una pantalla y el ladrón está ahí, en su misma planta, **esa planta sale vacía**: ni estorbos, ni botín (0x0C1E). La persecución final va siempre limpia.

## Los estorbos dan la vuelta

![la avioneta vuelve](../imagenes/avioneta_da_la_vuelta.gif)

El que sale por un lado de la pantalla entra por el otro. Si se esquiva una avioneta nada más entrar, **vuelve a pasar** antes de salir, y puede matar.

## El botín, siempre igual

Dónde sale cada maletín y cada bolsa parece al azar, pero la cuenta empieza siempre en el mismo número (0x0AA5). En todas las partidas se reparten igual. En el primer intento están en la quinta pantalla, en la baja y en la segunda planta, y en la séptima, en la primera y en la azotea. Nunca los hay en los extremos ni en la del ascensor.

## 999.999 es el final

![el marcador lleno](../imagenes/marcador_lleno.gif)

Al pasar de ahí, el marcador se clava, suena la música de atrapar al ladrón y **se acaba la partida**, aunque queden vidas (0x167C). Los puntos están puestos a mano.

El nivel también tiene final: es un byte, y después del 256 vuelve el 1. Comprobado poniendo el nivel a mano.

## JRA, PCK, JGH

Entre los datos hay tres grupos de iniciales que no lee nadie (0x0882). No sabemos de quién son. Podrían ser quienes hicieron esta versión, pero la ROM no lo dice.

## Cosas menores

- **Se apaga solo**: tras 90 demostraciones, deja la pantalla en negro hasta que se pulse RETURN (0x0B26).
- **El título no se puede saltar**: lee el mando y no le hace caso. Son seis segundos.
- **La letra Z** está dibujada, pero no se copia nunca a la pantalla.
- **Dos sonidos** que no pide nadie: uno repetido y otro vacío.
