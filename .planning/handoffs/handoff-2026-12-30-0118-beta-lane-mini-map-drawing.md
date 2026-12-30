# HANDOFF — 2026-12-30 — The small map is drawn from above and waits for Alan's OK; nothing is placed

**Labels:** kind=product+docs · lane=beta-lane · branch=main · issues=none · areas=.planning/mini-town, docs/decisions, docs/playtests
**Time:** 2026-12-30 01:18 -05:00

★ START HERE: Alan's word on the small map's drawing (`.planning/mini-town/plan.jpg`, `size.jpg`, `route.jpg`), then build it in FFP Test from the town's own pieces. Done = he can fly in it there, with the piece count measured.

> Read on demand: CLAUDE.md, this file, then [the first desk asks](../../docs/decisions/2026-12-29-the-first-desk-asks-lesson-or-play.md). The session goes on (checkpoint, not a stop).

## STATE (verify before acting)
- HEAD: this record's commit on main, pushed. No game code changed since `0dc68e8fb`; its tests: 1,273 passed, 1 known failure (Shapecast in the hidden version). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test: 257 published, 258 saved and better left unpublished (the lesson's design changed). Public game: 2516, untouched. `python tools/place_versions.py 134748327517583`.
- Hidden PC version stopped. No agents this stretch.

## NEXT ACTION + PLAN
1. His OK on the drawing, then the map, made on the server for whoever is inside and removed after; far off to the side; sent only to them.
2. The lesson moves into it: quick half, then the second half that starts in the hangar.
3. Beginner rooms of at most 6 people. 4. Duels later on the same map.
- HOLDS, his go each: placing the map, publishing (say which game), a Play while he is at the PC, uploads, page or account changes, spending, bot matches, new mechanics.

## DECISIONS & WHY (this session)
- All rulings of the night: [the first desk asks](../../docs/decisions/2026-12-29-the-first-desk-asks-lesson-or-play.md), [beginners face each other](../../docs/decisions/2026-12-29-beginners-face-each-other.md) (6 people in all, not 6 others).
- The room grew from my first 650 studs to 1,520 x 860 (town 840 x 640): two real desks, a fan circle and a street to turn in don't fit in less.
- The lesson flies two laps: on one lap five steps had about 15 s.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, global CLAUDE.md, MEMORY.md. Commit by exact path; other sessions work in this folder.

## CARRY NOTES / GOTCHAS
- The drawing's ground (roads, grass, river) is drawn, not made: the real rug is uploaded tiles of today's streets, so this layout needs new ground, from plain parts or new tiles (an upload, his go).
- Building positions are the `TOWN` table in `.planning/mini-town/plan.py`. Its pictures (`pieces/`) are only on this PC.
- The ten buildings are 1,619 pieces, counted in the hidden PC version; the whole is an estimate until built.
- Everything told to the match engine uses `roundNow()`, never `os.clock()`.
- `STATE.md` is far over its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- `4ff0b0d4e`, `2d79fc040`, `2c0bd36d8` rulings and load numbers, and this record's commit. Other commits since 23:32 are another session's (slow heal, special modes).
- Queued: his phone checks of 257, step 5 of the [plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md), the page video, creators' reports.

## KNOWLEDGE UPDATED
- The first-desk decision page (the drawing). Checker: run by the commit hook.

## POINTERS
- [Loading and room moves](../../docs/playtests/2026-12-30-what-loading-and-room-moves-cost.md), `tools/town_plan.py`, `assets/rug/replan-v4.json`, `src/server/FlightService.luau` (`AddPersistentPlayer`), `src/client/RangeStage.luau`.
