# The first strangers: most crash, and leave seconds later

**When:** 2026-12-22, live version 2414, records read at 15:31 (the game went public about 05:00).
**Who:** 29 people in their first match ever, almost all in beginner rooms. No name or account is kept.

## What the records say
| | |
|---|---|
| Left before their first match ended | 25 of 29 |
| Time in that match | half were gone by 1 min 49 s; a quarter by about 1 min |
| Went down | 51 times: **48 were crashes**, 3 were anything else |
| Crashed at least once | 23 of 29 |
| Left soon after going down | 21 left after at least one down; 14 of them within 10 seconds |
| Folded somebody | 7 of 29 |
| Middle frame rate | PC 60, tablet 49, **phone 25** (5 of 8 phones under 30) |

Where the crashes were: 27 of 48 are marked "Open air", 5 by the centre towers, 5 at the ceiling, 3 in the ducts, the
rest by other towers.

## Why they crash (traced the same evening; 33 first matches by then, all in beginner rooms)
By then 29 of 33 had left before the end, 54 of 59 downs were crashes, 27 of 33 had crashed, and 16 of the 29 left
within 10 seconds of going down.

- **"Open air" is not empty.** `Telemetry.zone` knows six circles (five tower groups and the ceiling) and calls everything
  else Open air: the walls, windows, ceiling pipes, chalkboard and every toy tower outside a circle.
- **One touch is the end.** Anything steeper than 25 degrees destroys the plane at full health (`FlightRules.crashes`),
  with no warning first. The only wall tip (`tipWall`) shows after a scrape, never after a crash.
- **Something solid is always close.** Measured in First Fold with a starter-size box at the starter's speed (106 studs a
  second), 432 straight lines from the 12 takeoffs: half hit something within 8.6 s, the longest took 22 s. Flying
  straight on from takeoff, 7 of the 12 desks meet a tower after 4 to 8 s.
- So a new pilot crashes about once for every 73 s of flying.

Checked and not the main cause:
- **Lift running out:** a starter holds over 90 s; 49 of the 54 crashes came sooner.
- **Being shot at:** in 30 of 54 nobody had hit them lately.
- **A slow phone:** tablets at 50 frames a second crash as often as phones at 25 (1.0 a minute each; PC 0.6).
- **Not knowing how to steer:** no first crash came before 12 s, so they do find it. But nothing outside Training says how,
  and a phone's stick is invisible until a thumb lands on it (`TouchControls`).

Still not known: the object each one hit. From the next publish the record keeps it (`into`), and beginner rooms
[forgive walls](../decisions/2026-12-22-beginner-rooms-forgive-walls.md).

## What it does not say
- What each one hit: the record keeps the zone, not the object.
- Why they left. Leaving right after a crash is a pattern, not a reason; people also leave new games quickly anyway.
- 29 people is a small first day. Leaving is always written with the state DESTROYED, so that word proves nothing.

## By the evening
117 first matches by 20:50, the same picture, and what they shot and hit: [beginner wins plan](../plan/BEGINNER-WINS-PLAN.md).

## Again
`python tools/read_matches.py --since 2026-12-22` (its "left mid-match" counts everyone, not only first matches). The
table above keeps only people with `matches` = 0 on version 2414 or later; a fold's `v` counts seats from 1.
