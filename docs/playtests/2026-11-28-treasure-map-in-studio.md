# The Treasure Map in Studio, Alan's first looks

**Date:** 2026-11-28 · **Who:** Alan, from the concept-beside-Studio picture, then in his own Play · **Build:** `1f186b671` (standing still), then `04a0bca7e` (moving)

The map ran in Play from Codex's cut-out pieces, compared with his concept in
`.planning/playtime/treasure-map-concept-vs-studio.jpg`; the moving one is filmed in
`.planning/playtime/treasure-map-moving.mp4`.

## His notes
| # | What he said | What was done |
|---|---|---|
| 1 | Standing still: "it needs some like movement". "When one is ready, it needs to kind of bounce and slightly shake ... grabbing your attention that it's ready." | Ready stops (and the ready chest) hop, then shake, every 1.7 s. |
| 2 | "There needs to be a feedback whenever you click it. Right now, it's just like a check appears ... almost feels like a physical feedback." | A press squashes the stop; the tick stamps down, the stop jolts, gold bits fly, the coin sound plays, the prize's words rise. |
| 3 | "There also should be a collect all button." | Collect all: the Missions' green strip, bottom right, only while a prize waits; never the chest. |
| 4 | "The treasure box has a sort of movement. But you can't even click on it yet." | Open: the chest's opening and the "Pick one!" screen. |
| 5 | Moving, in his own Play: **"movement is good"**. | Nothing to change. |
| 6 | Its button, the name and the chest's coin opening. | His calls are in the [decision](../decisions/2026-11-28-treasure-map-moves.md). Open: all three to build. |

Not said: anything about the plane flying behind the stops, the place of Collect all, or the sounds (my calls; he played with
them in).

## The chest's opening and "Pick one!" (evening, from the Studio video `.planning/playtime/pick-one-in-studio.mp4`)
- "Everything looks good. It's just the things I pointed out." His words are in the
  [decision](../decisions/2026-11-28-treasure-map-moves.md): the pencil's tip must be on the prize that is given
  (fixed), and the chest should be a lot larger and wider, look like an opened wooden chest in 3D, with mounds of coins
  at the sides, a dip in the middle, and the prizes sitting inside it (not built). The wheel's chest pictures stay.
- Not said by him: the Rewards strips' places, the Take strip, the prize sheet, sound (my runs were muted).

## The bigger chest in Studio (that night)
- **"the collect all misses sometimes and doesnt collect everything."** Cause: Collect all sent one take per stop,
  0.12 s apart, and the server's click budget (six quick actions, then one per 0.25 s) dropped the rest without a
  word. Measured in Play: 13 of 15 taken the old way. Fixed: Collect all is one action (`takePlaytimeAll`); the server
  takes every stop reached, and the map stamps them one after another. Measured: 15 of 15, the chest left alone.
  **Dev: fill the treasure map** had the same fault (16 presses 0.15 s apart) and now spaces them 0.3 s.
- Not said yet: the bigger chest itself, the opening at its size, the pencil's tip, Open now.

