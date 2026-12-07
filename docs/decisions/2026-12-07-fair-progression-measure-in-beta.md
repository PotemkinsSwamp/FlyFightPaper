# Fair progression: leave today's numbers and measure in the beta

**Decided:** 2026-12-07 (Alan: "let's leave it and measure it in the beta")  
**Status:** decided; nothing changed in the game

## Decision
The levels, the levels that open each part and the Paper prices stay as they are for the beta. The beta's own records
(levels reached, Paper earned and spent: [telemetry plan](../plan/TELEMETRY-PLAN.md)) say how fast real players go, and
any change to these numbers waits for that. This closes the "Fair progression" bar on the
[beta roadmap](../plan/BETA-ROADMAP.md) and backlog item D9's test.

## Why
The pacing test (`python tools/pacing.py`, today's numbers, one session a day, every match an average one of about
1,190 XP) showed:

| Player | Level 22 (Eraser) | Level 40 (Pencil) | Level 50 (top) | Owns every part |
|---|---|---|---|---|
| 30 min a day | day 4 | day 16 | day 28 | day 108 |
| 1 hour a day | day 2 | day 8 | day 13 | day 44 |
| 2 hours a day | day 1 | day 4 | day 7 | day 19 |

- No part opens on levels 29-39 or 41-50 (21 of the 50 levels): the gap Alan saw on the level list (2026-12-05).
- Paper, not level, decides when a player gets a part: the hour-a-day player reaches level 40 on day 8 and can pay for
  the Pencil Launcher (32,000 Paper) on day 15. In the first four weeks no kind of player waits more than 3 days for a
  new part.
- The level bar is full after one to two weeks while buying goes on for a month or more; prestige, which starts it
  again, is Update 1.

The test is sums from the config files, not real play, so real hours come first. The two changes offered and not taken:
stretching the top levels so level 50 lands nearer the day everything is bought, and lowering the Pencil's level.
