# The sound

The MP3s come from running the cartridge's own sound routines and synthesising what they write to the chip (`tools/sonidos.py`): they are not recorded from an MSX.

| The tunes | |
|---|---|
| The title (0x321A) | <audio controls src="audio/musica_titulo.mp3"></audio> |
| Robber caught (0x323F) | <audio controls src="audio/musica_atrapado.mp3"></audio> |
| One life less (0x3176) | <audio controls src="audio/musica_vida_perdida.mp3"></audio> |

| The effects | |
|---|---|
| The footsteps (0x3118) | <audio controls src="audio/pasos.mp3"></audio> |
| The jump (0x3344) | <audio controls src="audio/salto.mp3"></audio> |
| A suitcase or a bag (0x3122) | <audio controls src="audio/botin.mp3"></audio> |
| A knock (0x3145) | <audio controls src="audio/golpe.mp3"></audio> |
| The lift arrives (0x3366) | <audio controls src="audio/campanilla.mp3"></audio> |
| The count of the time left, with the same bell | <audio controls src="audio/cuenta_del_tiempo.mp3"></audio> |

## The title music does not exist

It is **the other two, one after the other**. In the ROM, the notes for losing a life and those for catching the robber are next to each other. The title's starts on the first ones, and since there is no end mark there, it carries on into the second.
