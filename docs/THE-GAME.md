# The game

A robber is getting away through a department store with three floors and a roof. The policeman has to touch him before time runs out or he reaches the end of the roof.

![the start](imagenes/arranque.gif) ![the game](imagenes/partida.gif)

*From the title to the game, and the first level up to the first escalator.*

![caught](imagenes/atrapado.gif)

*The end of that same game. It is played by a program that works with the rules of the listing (`tools/partida.py`), and catches him on the second floor with 29 units to spare. Nothing touched in memory.*

The policeman walks two dots per frame, and the robber one. A screen takes two seconds.

| Key | What it does |
|---|---|
| left and right | walk |
| space, or a joystick button | jump |
| down | duck; inside the lift, get out |
| up | get into the lift |
| ESC | pause |
| STOP | reset |

## Going up and down

![an escalator](imagenes/sube_izquierda.gif) ![the other](imagenes/sube_derecha.gif)

**The escalators** are at the ends and only go up. Just step on them.

![the lift](imagenes/ascensor.gif)

**The lift**, in the middle, is the only way down, and it does not reach the roof. It takes some four seconds per floor and rings a bell before arriving. Nothing can happen to anyone inside, but time keeps running.

## The time

It is 50 units of two seconds. With 10 or fewer, the panel changes colour.

![out of time](imagenes/tiempo_agotado.gif) ![he gets away](imagenes/se_escapa.gif)

*Out of time, and the robber reaching the end of the roof: both cost a life. The time and the positions have been set by hand.*

## The points

| | Points |
|---|---|
| a suitcase or a bag | 50 |
| each unit of time left, up to level 8 | 100 |
| from 9 to 16 | 200 |
| from 17 on | 300 |

![the suitcase](imagenes/coge_maletin.gif) ![the bag](imagenes/coge_bolsa.gif)

![one more life](imagenes/vida_extra.gif)

*You start with three spare lives, and get one more every 10,000 points, but never more than three. The 9,950 points have been set by hand.*

## The radar

![the radar](imagenes/radar.png)

*At the bottom is the whole building in miniature: the policeman in black, the robber in white and the lift in magenta.*

## The demo

![the demo](imagenes/demostracion.gif)

*The policeman walks by himself, and nothing touches him.*
