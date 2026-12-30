# HANDOFF — 2026-12-30 — Fan Circle, the first small map, is built and saved in FFP Test; Alan's phone is next

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/server, src/shared, src/client, docs/world
**Time:** 2026-12-30 01:54 -05:00

★ START HERE: Alan publishes FFP Test 259 (or gives his go), opens Dev > Match > "Fan Circle (in or out)" on his phone and reads the time it writes. Done = that time is known and he likes flying in it.

> Read on demand: CLAUDE.md, this file, then [Small maps](../../docs/world/small-maps.md). The session goes on (checkpoint, not a stop).

## STATE (verify before acting)
- HEAD: this record's commit on main, pushed. Tests: 1,275 passed, 1 known failure (Shapecast in the hidden version). `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py`.
- FFP Test: 257 published, 259 saved. 259 also holds 258's whole Crash Course in one room, whose design changed. Public game: 2516, untouched. `python tools/place_versions.py 134748327517583`.
- Hidden PC version stopped. No agents this stretch.

## NEXT ACTION + PLAN
1. His flight and the phone time.
2. The lesson moves into the map (quick half, then the second half that starts in the hangar); building the map spread over several frames, since others will be in a match.
3. Beginner rooms of at most 6 people. 4. Duels, first to 3, and the other three maps.
- HOLDS, his go each: publishing (say which game), a Play while he is at the PC, uploads, page or account changes, spending, bot matches, new mechanics.

## DECISIONS & WHY (this session)
- His OK on the four drawings: "Those look good. Those will work." ([decision](../../docs/decisions/2026-12-29-no-planes-fighting-while-away.md)).
- A map is copied from the classroom when needed, so no uploads and nothing extra in the place. It is turned a quarter because all desk code knows only north and south.
- The classroom's pictures and wood trim were added to its walls (not in the drawing): bare walls read as unfinished.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, global CLAUDE.md, MEMORY.md. Commit by exact path; other sessions work in this folder.

## CARRY NOTES / GOTCHAS
- What maps still lack is on their page, "Not there yet" (bots, the other desk's hangar, foot shadows, the light copy).
- A new file must first be made as an empty ModuleScript in Studio; `tools/studio_push.py` only fills existing ones.
- Moving a plane by hand in a test is undone by the server; steer it with `DevAim` instead.
- Everything told to the match engine uses `roundNow()`, never `os.clock()`. `STATE.md` is far over its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- `4cbad29d6` the four drawings, and this record's commit (Fan Circle).
- Queued: his phone checks of 257, step 5 of the [plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md), the page video, creators' reports.

## KNOWLEDGE UPDATED
- New page [Small maps](../../docs/world/small-maps.md), linked from HOME; the duel decision page. Checker: run by the commit hook.

## POINTERS
- `src/server/SmallTown.luau`, `src/shared/SmallMaps.luau`, `src/shared/Rooms.luau`; the other maps' build lists: `.planning/mini-town/four.py`; a picture: `.planning/mini-town/fan-circle-built.jpg`.
