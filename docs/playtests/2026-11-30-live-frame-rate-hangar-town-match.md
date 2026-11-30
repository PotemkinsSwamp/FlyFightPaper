# 2026-11-30: Alan's live frame rate in the hangar, over the town and in a 12-plane match

## What was run
Alan played in Studio Play on his PC, Studio in front, graphics at the top setting (10 of 10), Studio's 60 cap, after
the town rebuild and look pass (v1232). He flew a match (11 bots + him: 9-12 planes in the air at any moment), died,
went back to the hangar, took off, flew about two minutes across the town and landed. A read-only recorder on the Play
client logged every half second: frames, the slowest frame, render times, draw calls, triangles, camera spot and his
plane's state. A second logger noted which window was in front every quarter second; only the 143 s with Studio in
front count (with Studio behind, frames drop to 15 a second). Nothing in the game was touched.

## What it showed
| Where | Time | Frames a second | Slowest frame | Draw calls (avg / max) | Triangles (avg / max) |
|---|---|---|---|---|---|
| Hangar | 14 s | 60.0 | 20 ms | 864 / 988 | 614k / 688k |
| Flying in the match, over the town | 119 s | 59.8 | 346 ms once, otherwise 22 ms | 692 / 1,694 | 549k / 1,237k |
| Take-off, landing, dead camera | 10 s | 60.0 | 22 ms | — | — |

- The game sits at Studio's 60 cap everywhere. Drawing took about 4 ms of the processor and 2 ms of the graphics card
  of each 16.7 ms frame: lots of room on Alan's PC.
- **One freeze of 0.35 s** in two minutes of flying, near (736, 213, -104) heading south, while draw calls jumped from
  ~700 to 1,500-1,700: it looks like something drawn for the first time. Its cause was not measured.
- Draw calls and triangles go over the Stage 4g bars (1,000 and 1M) for a few seconds at a time, without costing frames
  on this PC. Phones are not measured.
- A first 8-second reading said 27 fps: Alan had clicked back to the chat partway. Readings now come with a
  front-window log ([lessons](../workshop/lessons.md)).

## What changed because of it
Nothing in the game. Next: tests in Play, then Alan's phone join.

Back to [playtests](README.md)
