# 2026-12-21: a tester on an old Mac, 53 to 58 frames a second, before the speed fixes

Alan: the player on a computer from 22:25 on 2026-12-20 was a tester, on an old Mac. "So 53 to 57 frames per second is
not bad, actually ... I would hope it could get better, especially because since he's a beginner, it's probably not going
to be the most intensive lobby for him. I wish we could get those frames better."

## What the match records say (16 whole matches, 22:17 to 00:32, all on version 2343)
- **The 12 matches they flew: 53 to 58 frames a second. The dips are the problem:** the slowest second of a match was 28
  to 46.
- **The worst readings (43 on average, slowest seconds 16 and 18) are from matches where they sat at the desk all eight
  minutes** (four of them), so probably away or in another window. Leave those out of any comparison.
- **The rooms were not light.** The tester had 22 to 32 matches behind them, not a beginner's few, and the bots were
  experienced (4 to 10 a match) and aces (1 to 7). Bots dress by skill, so most rooms held nine Legendary skins and one
  Mythical: close to the "best players' room" we measured.
- **Version 2343 had none of the speed work.** The faster trails and speed fixes 2 to 4 went live with **2360, Alan's
  publish, 2026-12-21, 00:43**. Same person, same kind of rooms: their next matches on 2360 are the fair before and after
  (`python tools/read_matches.py`, the pilot's `fps` and `low`).
- **Not known:** whether that Mac waits on its processor or its graphics chip. The records don't say.

## Alan's phone on 2360, the same night (00:47)
Two minutes of flying: **60 frames a second, slowest second 57.** 60 is the most Roblox gave that phone, so the record
can't say how much room is left. The room was light: 8 regular bots, 3 experienced, 1 rookie. Alan won't make a
MicroProfiler recording on the phone ("I'm not doing all that"): anything we need from a phone comes from the match record.

Numbers: [performance](../systems/performance.md) · Back to [playtests](README.md)
