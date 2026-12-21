# 2026-12-21: a tester on an old Mac, 53 to 58 frames a second, before the speed fixes

Alan: the player on a computer from 22:25 on 2026-12-20 was a tester, on an old Mac. "So 53 to 57 frames per second is
not bad, actually ... I would hope it could get better, especially because since he's a beginner, it's probably not going
to be the most intensive lobby for him. I wish we could get those frames better."

## What the match records say (16 whole matches, 22:17 to 00:32, all on version 2343)
- **Average 43 to 60 frames a second, mostly 53 to 58. The dips are the problem:** the lowest reading of a match was
  usually 28 to 46, in the two worst 18 and 16.
- **The rooms were not light.** The tester had 22 to 32 matches behind them, not a beginner's few, and the bots were
  experienced (4 to 10 a match) and aces (1 to 7). Bots dress by skill, so most rooms held nine Legendary skins and one
  Mythical: close to the "best players' room" we measured.
- **Version 2343 had none of the speed work.** The faster trails and speed fixes 2 to 4 went live with **2360, Alan's
  publish, 2026-12-21, 00:43**. Same person, same kind of rooms: their next matches on 2360 are the fair before and after
  (`python tools/read_matches.py`, the pilot's `fps` and `low`).
- **Not known:** whether that Mac waits on its processor or its graphics chip. The records don't say.

Numbers: [performance](../systems/performance.md) · Back to [playtests](README.md)
