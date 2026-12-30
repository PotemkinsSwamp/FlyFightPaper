# HANDOFF — 2026-12-30 — Fan Circle looks like the classroom and hides the hangars from each other; Alan looks next

**Labels:** kind=product · lane=beta-lane · branch=main · issues=none · areas=src/server, src/shared, docs/world, .planning/mini-town
**Time:** 2026-12-30 02:12 -05:00

★ START HERE: Alan's word on the new Fan Circle (FFP Test 261, Dev > Match > "Fan Circle (in or out)") and on the glow's numbers. Done = he says the map is right and its time on his phone is known.

> Read on demand: CLAUDE.md, this file, then [Small maps](../../docs/world/small-maps.md). The session goes on (checkpoint, not a stop).

## STATE (verify before acting)
- HEAD: this record's commit on main, pushed. Tests: `cd /d/FlyFightSteam; FFP_GAME=D:/FlyFightPaper python tools/run_tests.py` (1 known failure, Shapecast; the film-bots test fails now and then).
- FFP Test: 257 published, 261 saved (it also holds the old whole Crash Course in one room). Public game: 2516, untouched.
- Hidden PC version stopped. No agents this stretch.

## NEXT ACTION + PLAN
1. His look and the phone time. 2. The other three maps, each checked with `sight.lua` before he sees it. 3. The quick lesson in Fan Circle, the map built over several frames.
4. Beginner rooms of at most 6. 5. Duels, with the glow.
- HOLDS, his go each: publishing (say which game), the glow (his idea, my numbers), a Play while he is at the PC, uploads, page or account changes, spending, bot matches.

## DECISIONS & WHY (this session)
- His rulings and the glow: [the duel page](../../docs/decisions/2026-12-29-no-planes-fighting-while-away.md).
- Fan Circle's rug grew by two tiles to the right to take in two tall buildings; the sweet shop and the scissors house made room for the pencil tower and the tissue box.
- Ceiling 520, not 450: windows, blackboard and planets fit as they are.

## CONSTRAINTS / PRINCIPLES
- AGENTS.md, global CLAUDE.md, MEMORY.md. Commit by exact path; other sessions work in this folder.

## CARRY NOTES / GOTCHAS
- `sight.lua` runs with `python tools/studio_cli.py execute_luau` (its "code" may be a file). Studio keeps the first copy of a module it reads; the file works round it.
- The hidden PC version doesn't carry tags, so the blackboard is blank there until the tag "ChalkLeaderboard" is put on by hand.
- Landing was tested before the desks moved; still missing in maps: their page, "Not there yet".
- Everything told to the match engine uses `roundNow()`. `STATE.md` is far over its 60 lines.

## WHAT SHIPPED / OTHER QUEUED
- `d498a7410` Fan Circle, and this record's commit.
- Queued: his phone checks of 257, step 5 of the [plan](../../docs/plan/AFTER-THE-FIRST-MATCH-PLAN.md), the page video, creators' reports.

## KNOWLEDGE UPDATED
- [Small maps](../../docs/world/small-maps.md) and the duel page. Checker: run by the commit hook.

## POINTERS
- `src/server/SmallTown.luau`, `src/shared/SmallMaps.luau`, `.planning/mini-town/sight.lua`, `fan-circle-built.jpg`.
