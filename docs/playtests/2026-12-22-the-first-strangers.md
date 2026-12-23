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
- 29 people is a small first day. Leaving is always written with the state DESTROYED, so that word proves nothing (fixed in the code
  the same night; true from the next publish on).

## By the evening
117 first matches by 20:50, the same picture, and what they shot and hit: [beginner wins plan](../plan/BEGINNER-WINS-PLAN.md).

## When they quit: in the ten seconds after a crash (22:10, 130 first matches, version 2414 and later)
113 of the 130 left before the end: 50 of them within 10 s of going down, 63 within 20 s, 26 without ever going down.

| Where they are | Quits for every 100 s a player spends there |
|---|---|
| Before their first crash | 0.3 |
| **The first 10 s after going down** | **2.0, seven times as many** |
| 10 to 16 s after | 0.8 |
| 16 to 30 s after, most flying again | 0.2 |

- **The wait is long beside the flying.** The middle life is 30 s in the air; from going down to flying again takes 16 s in
  the middle case and over 26 s for one in four: 4 s folded, about 7 s at the desk, 4 s of takeoff. The first time is the longest
  (18 s): that is when the mechanic's call dims the screen.
- Those who get back in the air stop quitting. That fits "the wait loses them", and also "the ones who were going to quit have
  quit": the records can't tell which. Only trying a shorter wait can.
- **PC players leave as fast as phone players** (3 in 10 still there at 3 minutes, against 4 in 10), though they crash less
  and hit more. So thumbs on glass are not the main reason.
- 16 of the 103 on a phone or tablet never fired a shot, none of the 27 on a PC; half of those 16 hardly flew.

## The forgiving walls, a first look (22:46, 22 first matches on version 2428)
| | Before (119) | Since (22) |
|---|---|---|
| Still there at 3 minutes | 36% | 10 of 22 |
| Crashes a minute of flying | 1.0 | 0.66 (33 in 50 minutes) |
| Shot down a minute of flying | 0.07 | 0.26 (13) |
| Walls hit and survived | none | 98 |

- **They crash about a third less, and are shot down more,** so going down altogether has hardly moved (1.09 to 1.01 a minute). If nothing had changed, as few as 33
  crashes would be about a 1 in 130 chance. In 11 of the 13 times one was shot down, the bot found them with a third of their health or less: walls (or an earlier bot) had done most of it.
- **Staying can't be judged on 22**, and Alan's paid Earnaldo testers may be among them.
- A first look at 22:10 on 11 matches showed no drop in crashes (0.93 a minute). It was too small: wait for about 100.

## "Too boring, need a more expensive plane" (a player's comment, passed on by Alan; counted over 160 first matches)
Alan reads it as the basic plane being dull, with the presets there but not obvious enough.
- **159 of 160 first flights were in the starter plane** (fly first, his order of 2026-12-18); 66 never flew anything else.
- **94 did change, and 88 of those took the Fighter first**, the one the mechanic points at. The Fighter is the starter plane with a Thumbtack added: same body, nose, wings, tail
  and colours. Only 5 first took one that looks different (Striker 4, Scout 1).
- In the Fighter they do nearly twice the damage a minute (42 against 22) and hit more (8.5% of shots against 4.8%). Part of that is practice: it always comes second.
- Those who changed stayed longer, but only people who stay get the chance to change: no proof.

## "Hard to aim", "add some interesting rewards" (two more comments, passed on by Alan 2026-12-23; counted over 166 first matches)
- **Aim:** 59 never hit anything, 56 of them among the 138 on a phone or tablet ([plan](../plan/EASY-AIM-PLAN.md)).
- **Rewards:** 28 of 166 finished their first match. The welcome chest, the report card and the Gift Calendar all wait for its end, so 5 in 6 left before our first reward; only a first takedown pays earlier (100 Paper), and 37 got one.

## Again
`python tools/read_matches.py --since 2026-12-22` (its "left mid-match" counts everyone, not only first matches). The
table above keeps only people with `matches` = 0 on version 2414 or later; a fold's `v` counts seats from 1.
