# Health comes back by itself, slowly, in every match (2026-12-29; built 2026-12-30, not published)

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

## Alan's two questions: the desk and assists (the same evening; the assist answer is Claude's, not agreed; the desk rule is Alan's)
"What happens with the assist system? If they heal all that damage, do you no longer get an assist?" and "repairing at the desk has to give you more of a benefit than repairing naturally."

**Assists: healing takes nothing away from the shooter.** Damage counts for 15 seconds after the hit (`combat.assist_window_seconds`) and for an assist it has to be 10% of the plane's health. That stays, healed or not. Outside beginner matches healing starts after 10 seconds, so when the damage stops counting only about 8% has come back. A desk repair wipes it at once, as today (Alan 2026-10-17).

**The desk (Alan's own rule, 2026-12-30, instead of Claude's "the air heals to half").** "In the air ... it heals you all the way at first. Then it heals you a little less than all the way. Then it heals you less than that. ... every time you end up healing, it lowers. And the only way to restart it is to go back to the desk. And then if you go back to the desk, it heals you completely full."

- **In the air:** the first heal goes to full, and every heal lowers how far the next one goes.
- **At the desk:** completely full in 3 seconds, and the air heals to full again. A new plane starts fresh too.
- **So the desk's old price goes:** each repair there shrank the plane's full health; that shrinking moved from the desk to the air ([how it works](../systems/desks-and-service.md#repair-and-health-in-the-air)).

**It lowers by how much was healed** (Alan, 2026-12-30: "Yes, by damage"). *Claude's starting numbers:* 30% of it, never under 40% of full health. A scratch costs next to nothing, a big heal costs more:

| Hit again and again for | The air heals you to |
|---|---|
| half your health | 100, 85, 75, 63% |
| a quarter | 100, 93, 87, 81% |
| a scratch (5%) | 100, 99, 97, 96% |

Any heal broken off by a hit counts for what it gave back. The health bar shows the part the air can't reach any more as torn off. The same rule in beginner matches, only faster.

## Settled when it was built (2026-12-30)
- **A plane wet from spitballs doesn't heal:** the soaking is a hit each second. Dry it at a fan or the desk first (Claude's choice).
- **Holes in the paper** now show health against the full plane, so the part the air can't bring back stays torn until the desk.
- **The match record** keeps when each wall was hit in a beginner room (`wallAt`) and how much health came back in the air (`healed`).
- **Checked:** in tests, and in a muted Studio match: bots in a normal room began to heal 10 seconds after their last hit, each time less far; in a beginner room my plane began after 4; the desk made a worn plane whole in 3 seconds. Not checked: whether fights feel right with it, and a phone.
- **The numbers to watch:** crashes a minute in first matches (0.58 today), and outside beginner rooms how many chased planes get away.

Back to [decisions](README.md)
