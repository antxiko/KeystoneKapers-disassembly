# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `keystonekapers.rom` (32,768 bytes, sha1 `fb4724b8159beae132f89f394f71ce3934a61ae2`):

    make comprueba    # the sha256 of the dump
    make              # trace, listing, byte for byte reassembly and checks
    make test         # the tests (the game ones need PIL and numpy, and take 10 minutes)
    make imagenes     # the pictures of the site
    make gif          # the GIFs
    make musica       # the MP3s (needs lameenc)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| bytes of the cartridge | 16,384 |
| of them, code | 5,590 |
| and data, named | 10,794 |
| of the data, padding at the end | 3,220 |
| unidentified bytes | 0 |
| instructions | 2,688 |
| commented instructions | 1,404 (52.2%) |
| routines and labels | 332 |

The 16 levels on the 8 screens, 384 pictures drawn from the ROM, are the same dot by dot as those of the cartridge running. Everything is measured on our own emulator, not on a real MSX.

## In the BIOS's place

The dump is 32 KB, but it is the same 16 KB twice. The BIOS looks for cartridges at 0x4000, finds the second copy, and that one tells it to jump to the first, which is right where the BIOS lives. From there the game goes its own way: it has its own interrupt and talks directly to the video, the sound and the keyboard. It never calls the BIOS.

## Everything is an object

The policeman, the robber, the twelve hazards and the lift are **fourteen records of eleven bytes**, all alike: what it is, where it is, which way it is going, which frame it is on. A single routine moves them (`da_un_paso`, 0x1386) and another draws them (`dibuja_objeto`, 0x13C2).

The movements are lists of steps. The jump is 30; the ride up the escalator, 34.

## Two sets of sprites

The policeman has different drawings facing each way. When he turns, the game does not change his drawing: it changes **the whole set of sprites at once**, with a single video register. That is why everything else is repeated in both.

## Taking turns

The main loop (`un_cuadro`, 0x0199) moves the policeman and the hazards on every frame. The rest take turns: on one frame it is the robber's, on the next the radar's. That is why the robber is half as fast.

## How the robber decides

If he is on the policeman's floor, he runs the other way. If not, he heads for the escalator that takes him further off (`decide_huida`, 0x0F40). The hazards do not affect him, and he can go down. On the ground floor, on the right, there is no way out: he stands still in the corner.

## The data, packed tight

The drawings and the screens are compressed: 4,755 bytes that turn into 10,096 (`descomprime`, 0x1BC4).
