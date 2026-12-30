# Health comes back by itself, slowly, in every match (2026-12-29; not built)

**Decided by:** Alan. "I don't hate the slow heal idea it could be in every match not only beginners. But way slower out of beginners."
**Why:** new players hit about three walls and the third ends them, because nothing gives health back but the desk, and 85% never repair there ([numbers](../playtests/2026-12-29-how-beginners-crash.md)). In the other rooms 84% never repair either (571 people's matches since version 2441).

## Starting numbers (Claude's, not agreed)
| | Starts after this long without a hit | Speed: empty to full would take |
|---|---|---|
| Beginner matches | 4 seconds | 10 seconds |
| Every other match | 10 seconds | 60 seconds |

- **Any hit starts the wait again:** a shot, a wall, a scrape, a ram.
- **Why 10 seconds in the other matches:** from the first hit to a takedown takes 6 seconds in the middle case, under 12 in three of four. So nobody heals in the middle of a fight, only after getting away.
- **Bots:** in beginner matches they don't heal, or they would get harder to take down; in the others they heal as people do.
- **The torn paper closes as the health comes back,** so it shows without words.

## Alan's two questions: the desk and assists (the same evening; the answers are Claude's, not agreed)
"What happens with the assist system? If they heal all that damage, do you no longer get an assist?" and "repairing at the desk has to give you more of a benefit than repairing naturally."

**Assists: healing takes nothing away from the shooter.** Damage counts for 15 seconds after the hit (`combat.assist_window_seconds`) and for an assist it has to be 10% of the plane's health. That stays, healed or not. Outside beginner matches healing starts after 10 seconds, so when the damage stops counting only about 8% has come back. A desk repair wipes it at once, as today (Alan 2026-10-17).

**The desk: today a repair there has a price,** the plane's full health shrinks a little each time ([repair math](../systems/desks-and-service.md)): repaired from half, it is at 92% for the rest of that life. With free healing in the air the desk would be the worse choice. So:

| | In the air | At the desk |
|---|---|---|
| How far | up to half; three quarters in beginner matches | all the way to full |
| How fast | the table above | 3 seconds |
| Price | none | none: the shrinking goes (this changes the [vision](../vision/VISION.md)'s "accumulates life-specific maximum-health wear", so it needs his yes) |
| Lift and Boost | not touched | filled, as today |

A plane above the limit doesn't heal in the air and never loses health to it.

## To settle when it is built
- What a plane wet from spitballs does.
- The match record keeps the time of each wall hit from the same version on.
- **The numbers to watch:** crashes a minute in first matches (0.58 today), and outside beginner rooms how many chased planes get away.

Back to [decisions](README.md)
