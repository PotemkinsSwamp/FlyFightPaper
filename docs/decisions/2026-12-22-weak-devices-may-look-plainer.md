# Weak devices may look a little plainer to run faster, and flying should feel smoother

**Decided:** 2026-12-22 (Alan, late evening)
**Status:** his direction; nothing built. It narrows [Never trade looks for frame rate](2026-10-10-no-quality-cuts-for-fps.md) for slow devices only: everybody else's picture stays as it is.

**Alan:** "if you're not getting 60 frames, because the nose lags behind the cursor, it feels so choppy ... on phones, that must be a huge thing. So a lot of people might
just be leaving because the game just feels impossible to play ... I'm wondering if we can increase the frame rate on lower end devices without it looking horrible. And also, make it
more smooth to fly at the same time. So that's what we're going to do next."

## What the live records say (142 people in the public beta, 2026-12-22)
| Device | People | Slowest quarter | Middle | Under 30 a second |
|---|---:|---:|---:|---:|
| Phone | 70 | 24 | 38 | 37% |
| Tablet | 46 | 36 | 51 | 19% |
| PC | 26 | 56 | 60 | none |

| First match ever, frames a second | People | Shots that hit | Left before its end |
|---|---:|---:|---:|
| Under 20 | 14 | 1.0% | 78% |
| 20 to 30 | 18 | 2.6% | 83% |
| 30 to 45 | 23 | 6.7% | 86% |
| 45 to 56 | 27 | 7.4% | 96% |
| 56 and up | 54 | 8.8% | 77% |

- **He is right that it spoils the game:** under 20 frames a second people hit about a ninth as often as at full speed.
- **Not proven: that it makes them leave.** Most first-timers leave early at every frame rate. Few people a row, and somebody who left at once has no frame rate in the record.
- Run it again: `python tools/read_matches.py`, under "first matches at".

## What the code does today
- **Every new player starts on High graphics,** weak phones too (`ProfileSchema`, `quality = "High"`): shadows for the whole town, light rays and glow. Low and Medium exist in Settings;
  nothing picks them for a slow device.
- **The nose trails the cursor by about 155 ms even at 60 frames a second** (worked out from `FlightRules.autopilot`, `autopilot_settle_per_s` 8 and `orientation_response` 35; not measured in
  Play), and by about 180 ms at 11. So the wait is mostly built in. What a slow picture adds is jumps: in the same steady turn the nose moves 1 degree between pictures at 60, 2 at 30, 5.5 at 11.
- So these are two jobs: more frames on weak devices, and a nose that follows sooner or a view that hides the wait, for everybody.
- **Not known: what slows the phones,** drawing the town or our own scripts. The record keeps only the average and the worst second.

Pages it touches: [performance](../systems/performance.md), [flight](../systems/flight.md). Back to [decisions](README.md)
