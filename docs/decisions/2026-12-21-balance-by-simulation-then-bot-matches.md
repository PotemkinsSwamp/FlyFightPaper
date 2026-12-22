# Balance is tested by simulation first, then bot matches, then real players

**Decided:** 2026-12-21 (Alan: "yes, build the simulation and run the bot matches tonight")
**Status:** the simulation is built and agrees with the saved matches; how to run each: [weapons](../systems/weapons.md#tuning-numbers).

## Decision
- **Guns and whole planes are judged together,** in three steps: a simulation of thousands of matches, live bot matches for the
  five most suspicious planes, then real players' match records after the beta opens.
- **The simulation must first agree with the saved real matches;** if it can't, it is dropped.
- **Unfair:** a plane that wins more than 6 in 10 of its fights against planes a player of the same level could own. Under 4 in 10
  is too weak.
- New numbers go to Alan as one set for his yes; nothing in the game changes before it.

## Why
There are about 134,000 legal planes and the saved matches had flown 22 of them; a live match takes 8 minutes and tests five.
Alan wanted planes and guns tested together, not guns alone.

## First results (2026-12-22, the game's numbers as in version 2393)
Four muted bot matches, five planes at Veteran skill; the simulation's guess was written down before the first one:

| Plane | Guessed | Real wins (one standard error) |
|---|---|---|
| Courier Fold, 2 Paperclips + 2 Pellets | 63% | 67% (4) |
| Swift Fold, 3 Pellets | 63% | 54% (6) |
| Free plane, 4 Pellets | 56% | 50% (5) |
| Classic Fold, 2 Poppers | 30% | 35% (6) |
| Toilet Roll, 3 Spitballs | 21% | 32% (5) |

- Guns first, bodies after (Alan, 2026-12-22): a body can look bad only because of the guns. He was right: the gunships looked weak
  until the simulated people got the aim help real people have, then came out at 48 to 49%.
- New numbers for the Pellet and a bolt-action Paperclip are put to Alan, not decided.

Back to [decisions](README.md)
