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

## What it does not say
- What they hit. The record keeps the zone, not the object, and "Open air" has not been traced in the code.
- Why they left. Leaving right after a crash is a pattern, not a reason; people also leave new games quickly anyway.
- 29 people is a small first day. Leaving is always written with the state DESTROYED, so that word proves nothing.

## Again
`python tools/read_matches.py --since 2026-12-22` (its "left mid-match" counts everyone, not only first matches). The
table above keeps only people with `matches` = 0 on version 2414 or later; a fold's `v` counts seats from 1.
