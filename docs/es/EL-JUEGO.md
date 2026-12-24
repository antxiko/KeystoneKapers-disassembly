# El juego

Un ladrón se escapa por unos grandes almacenes de tres plantas y azotea. El policía tiene que tocarlo antes de que se acabe el tiempo o de que llegue al final de la azotea.

![el principio](../imagenes/arranque.gif) ![la partida](../imagenes/partida.gif)

*Del título a la partida, y el primer nivel hasta la primera escalera.*

![atrapado](../imagenes/atrapado.gif)

*El final de esa misma partida. La juega un programa que calcula con las reglas del listado (`tools/partida.py`), y lo caza en la segunda planta con 29 unidades de sobra. Nada tocado en la memoria.*

El policía anda dos puntos por cuadro, y el ladrón, uno. Una pantalla son dos segundos.

| Tecla | Qué hace |
|---|---|
| izquierda y derecha | andar |
| barra, o un botón del mando | saltar |
| abajo | agacharse; dentro del ascensor, salir |
| arriba | entrar en el ascensor |
| ESC | pausa |
| STOP | reiniciar |

## Subir y bajar

![una escalera](../imagenes/sube_izquierda.gif) ![la otra](../imagenes/sube_derecha.gif)

**Las escaleras mecánicas** están en los extremos y solo suben. Basta con pisarlas.

![el ascensor](../imagenes/ascensor.gif)

**El ascensor**, en el centro, es la única forma de bajar, y no llega a la azotea. Tarda unos cuatro segundos por planta y toca una campanilla antes de llegar. Dentro no le pasa nada a nadie, pero el tiempo corre.

## El tiempo

Son 50 unidades de dos segundos. Con 10 o menos, el marcador cambia de color.

![sin tiempo](../imagenes/tiempo_agotado.gif) ![se escapa](../imagenes/se_escapa.gif)

*Sin tiempo, y el ladrón que llega al final de la azotea: las dos cuestan una vida. El tiempo y los sitios están puestos a mano.*

## Los puntos

| | Puntos |
|---|---|
| un maletín o una bolsa | 50 |
| cada unidad de tiempo que sobre, hasta el nivel 8 | 100 |
| del 9 al 16 | 200 |
| del 17 en adelante | 300 |

![el maletín](../imagenes/coge_maletin.gif) ![la bolsa](../imagenes/coge_bolsa.gif)

![una vida más](../imagenes/vida_extra.gif)

*Se empieza con tres vidas de reserva, y dan una más cada 10.000 puntos, pero nunca más de tres. Los 9.950 puntos están puestos a mano.*

## El radar

![el radar](../imagenes/radar.png)

*Abajo está el edificio entero en pequeño: el policía en negro, el ladrón en blanco y el ascensor en magenta.*

## La demostración

![la demostración](../imagenes/demostracion.gif)

*El policía anda solo, y no le toca nada.*
