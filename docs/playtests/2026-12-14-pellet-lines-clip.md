# Pellet lines behind the plane: Alan's clip (2026-12-14, Studio on PC)

## What was tried
Alan sent a 5-second Studio clip with the lines circled: his plane pressed against the clock tower, firing the Paper
Pellet Gun, with the bot Pibbler right on top of it.

## What he found
Between normal shots, both guns drew long lines backward past the tail toward the camera.

## What changed
Found: the two guns' shots are aimed to meet at the target's distance; with the target closer than the guns (about
3 studs ahead of the plane's middle), the meeting point was behind them. Only the shooter's own screen did this (the
server already keeps that distance at 20 studs or more). Fixed in `Aircraft.converge`
([weapons](../systems/weapons.md)); tests 954, and 200 shots fired in Play all went forward.

Back to [playtests](README.md)
