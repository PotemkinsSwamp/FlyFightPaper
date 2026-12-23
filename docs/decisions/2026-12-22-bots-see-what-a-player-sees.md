# Bots see exactly what a player's camera shows

**Decided:** 2026-12-22 (Alan)
**Status:** not built. Next step of the beta lane.

## Decision
"The bots should have the same view as a player. Full stop." Not through walls, and behind them only as much as a player:
"they have somewhat of a wide view. They can still see to their sides and slightly behind them. So someone could dodge a ram if
they had fast enough reflexes and their plane had enough turn. But they have a certain camera view, and the bots should have the
same exact view as the players."

## Why
He tried to ram rookies and they turned away every time: "a person would not be this good at it". Every bot knew where every
plane would be 1.5 seconds on, behind it and through walls ([what was measured](../systems/bots.md)).

## What a player's camera shows (read from `ChaseCamera`, not built into bots yet)
24 studs behind the plane and 6 above, looking along the aim and tipped down about 4 degrees; 72 degrees up and down, which on
a 16:9 screen is about 104 across (52 to each side). It widens by up to 12 when faster than cruise, and pulls in when a wall is
behind. Because it hangs back, it shows about 31 studs to each side of the plane and a little behind it, close by. Far away it is
**narrower** than what bots see today: a cone of 60 degrees every way from the nose, to 900 studs.

Back to [decisions](README.md)
