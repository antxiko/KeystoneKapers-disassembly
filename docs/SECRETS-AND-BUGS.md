# Secrets and bugs

## Two traps for copies

On starting a game, the program writes a zero **over itself** and looks to see whether it has changed (0x0AD4). In the cartridge it cannot change, because it is ROM. If it does, somebody has copied it into RAM, and then it goes round in circles for ever.

In case somebody finds that one and takes it out, there is **another one hidden**. On starting it also wipes a second byte, and says nothing. Much later, on entering the fifth screen of the building, it looks at it: if it has been wiped, it jumps to a random address (0x0945). The game crashes far from where the trap is.

Both have been tried here, with the program put in RAM. In the Pony Canyon tape we have looked at, which is another version of the game, they are not there.

## The robber cheats

![the robber goes up](imagenes/ladron_arriba.gif)

The robber **cannot be cornered at an escalator**. If the policeman enters that screen on his floor, the game moves him up a floor on the spot, and if he was very close it gives him half a screen (0x098F). It happens at all three escalators.

## Where the robber is, there is nothing

If the policeman enters a screen and the robber is there, on the same floor, **that floor comes out empty**: no hazards, no loot (0x0C1E). The final chase is always clear.

## The hazards go round

![the plane comes back](imagenes/avioneta_da_la_vuelta.gif)

Whatever leaves by one side of the screen comes in by the other. If you dodge a plane just after entering, **it comes past again** before you leave, and it can kill.

## The loot, always the same

Where each suitcase and each bag turns up looks random, but the sum always starts from the same number (0x0AA5). They are laid out the same way in every game. On the first go they are on the fifth screen, on the ground and second floors, and on the seventh, on the first floor and the roof. There are never any at the ends or on the lift's screen.

## 999,999 is the end

![the panel full](imagenes/marcador_lleno.gif)

Past that point the score sticks, the music for catching the robber plays and **the game is over**, even if you have lives left (0x167C). The points have been set by hand.

The level has an end too: it is one byte, and after 256 comes 1 again. Checked by setting the level by hand.

## JRA, PCK, JGH

Among the data there are three sets of initials nobody reads (0x0882). We do not know whose they are. They could be the people who made this version, but the ROM does not say.

## Smaller things

- **It switches itself off**: after 90 demos it leaves the screen black until RETURN is pressed (0x0B26).
- **The title cannot be skipped**: it reads the joystick and takes no notice. It lasts six seconds.
- **The letter Z** is drawn, but never copied to the screen.
- **Two sounds** nobody asks for: one a repeat and the other empty.
